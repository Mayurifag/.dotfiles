import fcntl
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent
STATE = Path.home() / ".local/state/plannotator-factory"
PLANNOTATOR = Path.home() / ".local/share/mise/shims/plannotator"


def save(state):
    temp = STATE / "queue.tmp"
    temp.write_text(json.dumps(state))
    temp.replace(STATE / "queue.json")


def call(*args, body=""):
    result = subprocess.run(
        [PLANNOTATOR, "inbox", *args],
        check=False,
        cwd=ROOT,
        input=body,
        capture_output=True,
        text=True,
        timeout=45,
    )
    if result.returncode:
        raise RuntimeError(result.stderr.partition(":")[0][:80] or "Inbox unavailable")
    return json.loads(result.stdout)


def coordinator(session, *args, body=""):
    return call("coordinator", *args, "--session", session, "--json", body=body)


def inbox(session, action, **fields):
    return call("call", "--session", session, action, "-", body=json.dumps(fields))


def card(session, op, **fields):
    return inbox(session, "card", op=op, project_path=str(ROOT), **fields)


def cards(session):
    listing = card(session, "list", asked_by="anyone", include_resolved=True)
    if listing["project"] is None and not listing["cards"]:
        return {}
    if Path(listing["project"]["root"]).resolve() != ROOT:
        raise RuntimeError("Unexpected Factory project")
    return {item["id"]: item for item in listing["cards"]}


def resource(target):
    if target.startswith("/"):
        path = Path(target).resolve(strict=True)
        git = subprocess.run(
            [
                "git",
                "-C",
                path,
                "rev-parse",
                "--path-format=absolute",
                "--git-common-dir",
            ],
            check=False,
            capture_output=True,
            text=True,
            timeout=10,
        )
        return str(
            Path(git.stdout.strip()).resolve(strict=True)
            if not git.returncode
            else path
        )
    if "://" in target:
        url = urlsplit(target)
        if url.scheme not in {"https", "http"} or not url.hostname:
            raise ValueError("Expected an HTTP site")
        return url.hostname
    if not re.fullmatch(r"[a-zA-Z0-9._-]+", target):
        raise ValueError("Expected a path, site or resource name")
    return target.lower()


def active_job(state, key):
    job = state["jobs"][key]
    current = cards(state["session"])[key]
    if (
        current["column"] not in {"in_progress", "in_review"}
        or job["thread"] not in current["threads"]
    ):
        raise RuntimeError("Task is not active")
    return job


def reserve(state, key, targets):
    job = active_job(state, key)
    wanted = sorted(set(map(resource, targets)))
    if not wanted or (job.get("held") and job["held"] != wanted):
        raise RuntimeError("Missing or changed target")
    if any(
        set(wanted).intersection(j.get("held", []))
        for j in state["jobs"].values()
        if j is not job
    ):
        job["waiting"] = wanted
        save(state)
        print("waiting")
        return
    job["held"] = wanted
    job.pop("waiting", None)
    save(state)
    print("reserved")


def verify_request(session, thread, message):
    view = inbox(
        session, "read_thread", thread_id=thread, message_id=message, format="full"
    )
    records = {m["id"]: m for m in view["thread"]["messages"]}
    request = records[message]
    notices = {"coordinator_note", "plan_result", "review_verdict", "reask"}
    if (
        request["thread_id"] != thread
        or request["author"]["kind"] != "person"
        or not request["reply_to"]
        or not request["body"].strip()
        or notices.intersection(request)
    ):
        raise ValueError("Expected the person's original request in the worker thread")
    return records[thread]["launch"]["session"]


def handoff(state, key, message):
    job = active_job(state, key)
    thread = job["thread"]
    worker = os.environ["OPENCODE_SESSION_ID"]
    if verify_request(worker, thread, message) != worker:
        raise RuntimeError("Only the assigned worker can flag a request")
    sent = job.setdefault("forwarded", [])
    if message in sent:
        print("Already forwarded")
        return
    sent.append(message)
    pending = state.setdefault("handoffs", {})
    pending[message] = {"card": key, "thread": thread}
    save(state)
    print("Pending coordinator verification")
    if len(pending) == 1 and not state["paused"]:
        coordinator(
            state["session"],
            "remind",
            "--in",
            "1m",
            "--note",
            "Check python3 ~/Factory/queue.py pending per ~/Factory/AGENTS.md. "
            "Verify each original request before routing.",
        )


def route(state, message, *titles):
    session = state["session"]
    source = state["handoffs"][message]
    thread = source["thread"]
    if not titles or any(not title.strip() for title in titles):
        raise ValueError("Supply one title per requested task")
    items = cards(session)
    item = items[source["card"]]
    if (
        thread not in item["threads"]
        or item["column"] not in {"in_progress", "in_review", "done"}
        or (
            item["column"] != "done"
            and coordinator(session, "agent", thread)["doing"] == "stopped"
        )
    ):
        raise RuntimeError("Source task stopped or no longer linked")
    verify_request(session, thread, message)
    existing = {item.get("idempotency_key") for item in items.values()}
    for number, title in enumerate(titles, 1):
        key = f"{message}-{number}"
        if key not in existing:
            card(
                session,
                "create",
                title=title,
                column="todo",
                say=f"Factory request: {message}. Task {number}.",
                idempotency_key=key,
            )


def handle_handoffs(state, command, *args):
    session = state["session"]
    if os.environ["OPENCODE_SESSION_ID"] != session:
        raise RuntimeError("Only the Factory coordinator can process handoffs")
    pending = state.get("handoffs", {})
    if command == "pending":
        print(json.dumps({"paused": state["paused"], "handoffs": pending}))
        return
    if state["paused"]:
        raise RuntimeError("Factory intake paused")
    if not args or args[0] not in pending:
        raise ValueError("Expected a pending message ID")
    coordinator(session, "list")
    if command == "route":
        route(state, *args)
    elif len(args) != 1:
        raise ValueError("Expected dismiss MESSAGE_ID")
    del pending[args[0]]
    save(state)
    print("Processed", args[0])


def eligible(item, session):
    if item["column"] != "todo":
        return False
    owner = (item.get("agent") or {}).get("session")
    if not owner:
        return (
            not item["threads"]
            and item["created_by"]["kind"] == "person"
            and (
                item["moved_by"]["kind"] == "person"
                or item["moved_by"].get("session") == session
            )
        )
    return owner == session and (item.get("said") or "").startswith(
        "Factory request: msg_"
    )


def mark_started(session, key, thread):
    card(session, "move", card_id=key, column="in_progress", thread_id=thread)


def archive_finished_thread(session, thread):
    view = inbox(session, "read_thread", thread_id=thread, limit=1)
    conversation = view["thread"]
    if conversation["resolved_at"] or conversation["open_questions"]:
        return
    messages = conversation["messages"]
    if not messages or messages[-1]["author"]["kind"] != "agent":
        return
    if any(
        step["status"] not in {"done", "dropped"}
        for checklist in view["steps"]
        for step in checklist["steps"]
    ):
        return
    inbox(session, "resolve_message", message_id=thread)


def finish_worker(session, thread):
    agent = coordinator(session, "agent", thread)
    if agent["how"] != "started":
        return True
    if agent["doing"] not in {"ended", "stopped"}:
        if agent["doing"] != "idle" or agent["blocked_on"] is not None:
            return False
        try:
            result = coordinator(session, "stop", thread)
        except RuntimeError as error:
            if str(error) == "person_took_over":
                return True
            raise
        if not result["stopped"] and result["run"] != "stopped":
            return False
    archive_finished_thread(session, thread)
    return True


def tick(state):
    paused = state.get("paused", True)
    jobs = state["jobs"]
    if paused and not jobs:
        return
    session = state["session"]
    items = cards(session)
    queue = sorted(
        key
        for key, item in items.items()
        if not paused and key not in jobs and eligible(item, session)
    )
    if not jobs and not queue:
        return
    live = coordinator(session, "list")
    threads = {t["id"]: t["name"] for t in live["threads"]}
    for key, job in list(jobs.items()):
        item = items.get(key)
        if not item or (paused and item["column"] != "done"):
            continue
        if not job.get("thread"):
            matches = [t for t, name in threads.items() if name.endswith(key[-10:])]
            if len(matches) != 1:
                if item["column"] in {"done", "dropped", "todo"}:
                    del jobs[key]
                    save(state)
                continue
            job["thread"] = matches[0]
            save(state)
        thread = job["thread"]
        if item["column"] in {"done", "dropped"}:
            if thread in threads:
                if (
                    item["column"] == "done"
                    and thread in item["threads"]
                    and not finish_worker(session, thread)
                ):
                    continue
                coordinator(session, "done", thread)
                del threads[thread]
            del jobs[key]
            save(state)
        elif thread not in item["threads"] and item["column"] in {
            "todo",
            "in_progress",
        }:
            mark_started(session, key, thread)
        elif (
            item["column"] == "in_progress"
            and job.get("waiting")
            and not any(
                set(job["waiting"]).intersection(j.get("held", []))
                for j in jobs.values()
            )
        ):
            coordinator(
                session,
                "tell",
                thread,
                "Target available. Retry the reservation before working.",
            )
            del job["waiting"]
            save(state)
    for key in queue:
        item = cards(session).get(key)
        if not item or not eligible(item, session):
            continue
        title = " ".join(item["title"].split())[:65]
        request = item.get("said") or ""
        jobs[key] = {}
        save(state)
        try:
            launch = coordinator(
                session,
                "start",
                "--agent",
                "opencode",
                "--folder",
                str(ROOT),
                "--name",
                f"{title} · {key[-10:]}",
                "--body",
                "-",
                body=f"Factory task {key}. Load the factory skill. Read the card and plan only until Start. "
                f"Use this thread for all decisions. {request if request.startswith('Factory request: msg_') else ''}",
            )
        except RuntimeError as error:
            if str(error) in {"starts_full", "starts_today_full", "rate_limited"}:
                del jobs[key]
                save(state)
                return
            card(
                session,
                "move",
                card_id=key,
                column="in_progress",
                say=f"{request[:90]} Start failed: {error}. Check for an existing thread before moving back to Todo.",
            )
            raise
        jobs[key]["thread"] = launch["thread"]
        save(state)
        mark_started(session, key, launch["thread"])


def main(command, *args):
    os.umask(0o077)
    STATE.mkdir(parents=True, exist_ok=True)
    with (STATE / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        path = STATE / "queue.json"
        state = json.loads(path.read_text()) if path.exists() else {"jobs": {}}
        if command in {"activate", "pause"}:
            session = os.environ["OPENCODE_SESSION_ID"]
            coordinator(session, "list")
            if state.get("session", session) != session and state["jobs"]:
                raise RuntimeError("Another coordinator has unfinished work")
            state.update(session=session, paused=command == "pause")
            save(state)
            print("paused" if state["paused"] else "active")
        elif command == "tick":
            tick(state)
        elif command == "reserve":
            reserve(state, args[0], args[1:])
        elif command == "handoff":
            handoff(state, *args)
        elif command in {"pending", "route", "dismiss"}:
            handle_handoffs(state, command, *args)
        else:
            raise ValueError(f"Unknown queue command: {command}")


if __name__ == "__main__":
    main(*sys.argv[1:])
