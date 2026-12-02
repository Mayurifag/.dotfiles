// Fork of opencode-awake 0.1.0. Adds wait-aware form and permission handling,
// shell and PTY activity tracking, reload hydration, and ownership-checked
// macOS lid-sleep recovery.

import { randomUUID } from "node:crypto";
import { execFile, spawn, spawnSync } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join } from "node:path";
import { promisify } from "node:util";
import { awakeRpcDefinition } from "../awake-rpc.mjs";

const tickMs = 15_000;
const graceMs = 60_000;
const lidMaxMs = 180 * 60_000;
const lidMinBattery = 20;
const ownerFile = join(
  process.env.XDG_STATE_HOME ?? join(homedir(), ".local", "state"),
  "opencode",
  "awake-pmset-owner",
);
const sharedKey = Symbol.for("local.awake.shared");
const sharedVersion = 8;
const readPmset = promisify(execFile);
const disabledSetting = /SleepDisabled\s+1/;
const registry = globalThis;

const endEvents = new Set([
  "session.execution.succeeded",
  "session.execution.failed",
  "session.execution.interrupted",
  "session.deleted",
  "session.idle",
]);
const heartbeatEvents = new Set([
  "session.step.started",
  "session.reasoning.started",
  "session.text.started",
  "session.tool.called",
  "session.tool.progress",
  "session.retry.scheduled",
  "session.compaction.started",
]);
const eventTypes = [
  "session.execution.started",
  ...endEvents,
  ...heartbeatEvents,
  "session.status",
  "session.shell.started",
  "session.shell.ended",
  "session.tool.input.started",
  "session.tool.success",
  "session.tool.failed",
  "form.created",
  "form.replied",
  "form.cancelled",
  "permission.asked",
  "permission.replied",
  "pty.created",
  "pty.updated",
  "pty.exited",
  "pty.deleted",
  "persistent-pty.added",
  "persistent-pty.updated",
  "persistent-pty.removed",
];

function processAlive(pid) {
  try {
    process.kill(pid, 0);
    return true;
  } catch (error) {
    return error.code !== "ESRCH";
  }
}

function processStart(pid) {
  const result = spawnSync("/usr/bin/env", [
    "LC_ALL=C",
    "/bin/ps",
    "-p",
    String(pid),
    "-o",
    "lstart=",
  ]);
  if (result.status !== 0) return;
  const value = result.stdout?.toString().trim().replace(/\s+/g, " ");
  return value || undefined;
}

export function createTracker(setActive, now = Date.now, alive = processAlive) {
  const running = new Set();
  const heartbeats = new Map();
  const waits = new Map();
  const waitCounts = new Map();
  const shells = new Map();
  const terminals = new Map();
  const ptyTools = new Map();

  const waiting = (sessionID) => (waitCounts.get(sessionID) ?? 0) > 0;
  const status = () => {
    const current = now();
    const activeSessions = new Set();
    for (const sessionID of running)
      if (!waiting(sessionID)) activeSessions.add(sessionID);
    for (const [sessionID, seen] of heartbeats)
      if (current - seen <= graceMs && !waiting(sessionID))
        activeSessions.add(sessionID);
    for (const sessionID of shells.values()) activeSessions.add(sessionID);
    return {
      activeCount: activeSessions.size + terminals.size,
      waitingCount: waitCounts.size,
    };
  };
  const update = () => setActive(status().activeCount > 0);
  const removeWait = (key) => {
    const sessionID = waits.get(key);
    if (!sessionID) return;
    waits.delete(key);
    const count = (waitCounts.get(sessionID) ?? 1) - 1;
    if (count > 0) waitCounts.set(sessionID, count);
    else waitCounts.delete(sessionID);
  };
  const clearWaits = (sessionID) => {
    for (const [key, owner] of waits) if (owner === sessionID) removeWait(key);
  };
  const ptyTool = (sessionID, id) => ptyTools.get(sessionID)?.has(id) === true;

  return {
    status,
    started(sessionID) {
      running.add(sessionID);
      heartbeats.delete(sessionID);
      update();
    },
    heartbeat(sessionID) {
      if (!running.has(sessionID)) heartbeats.set(sessionID, now());
      update();
    },
    ended(sessionID) {
      running.delete(sessionID);
      heartbeats.delete(sessionID);
      clearWaits(sessionID);
      ptyTools.delete(sessionID);
      update();
    },
    waitStarted(key, sessionID) {
      if (waits.get(key) === sessionID) return;
      removeWait(key);
      waits.set(key, sessionID);
      waitCounts.set(sessionID, (waitCounts.get(sessionID) ?? 0) + 1);
      update();
    },
    waitEnded(key) {
      removeWait(key);
      update();
    },
    shellStarted(id, sessionID) {
      shells.set(id, sessionID);
      update();
    },
    shellEnded(id) {
      shells.delete(id);
      update();
    },
    terminalStarted(id, pid) {
      if (!Number.isSafeInteger(pid) || pid <= 0) return;
      terminals.set(id, pid);
      update();
    },
    terminalEnded(id) {
      terminals.delete(id);
      update();
    },
    ptyToolStarted(sessionID, id) {
      const tools = ptyTools.get(sessionID) ?? new Set();
      tools.add(id);
      ptyTools.set(sessionID, tools);
    },
    ptyToolEnded(sessionID, id) {
      if (!ptyTool(sessionID, id)) return false;
      const tools = ptyTools.get(sessionID);
      tools.delete(id);
      if (tools.size === 0) ptyTools.delete(sessionID);
      return true;
    },
    hydrate(sessionIDs, pendingWaits) {
      running.clear();
      heartbeats.clear();
      waits.clear();
      waitCounts.clear();
      for (const sessionID of sessionIDs) running.add(sessionID);
      for (const [key, sessionID] of pendingWaits) {
        waits.set(key, sessionID);
        waitCounts.set(sessionID, (waitCounts.get(sessionID) ?? 0) + 1);
      }
      update();
    },
    sweep() {
      for (const [sessionID, seen] of heartbeats)
        if (now() - seen > graceMs) heartbeats.delete(sessionID);
      for (const [id, pid] of terminals)
        if (Number.isSafeInteger(pid) && pid > 0 && !alive(pid))
          terminals.delete(id);
      update();
    },
    clear() {
      running.clear();
      heartbeats.clear();
      waits.clear();
      waitCounts.clear();
      shells.clear();
      terminals.clear();
      ptyTools.clear();
      update();
    },
  };
}

function textContent(content) {
  if (!Array.isArray(content)) return "";
  return content
    .filter((part) => part?.type === "text" && typeof part.text === "string")
    .map((part) => part.text)
    .join("\n");
}

export function parsePtySpawn(content) {
  const block = textContent(content).match(
    /<pty_spawned>\s*([\s\S]*?)<\/pty_spawned>/,
  )?.[1];
  if (!block) return;
  const id = block.match(/^ID:\s*(\S+)\s*$/m)?.[1];
  const pid = Number(block.match(/^PID:\s*(\d+)\s*$/m)?.[1]);
  const status = block.match(/^Status:\s*(\S+)\s*$/m)?.[1];
  if (!id || status !== "running" || !Number.isSafeInteger(pid) || pid <= 0)
    return;
  return { id: `plugin:${id}`, pid };
}

export function applyEvent(tracker, event) {
  const type = event?.type;
  const data = event?.data;
  const sessionID = data?.sessionID;
  if (type === "session.execution.started" && typeof sessionID === "string")
    tracker.started(sessionID);
  else if (endEvents.has(type) && typeof sessionID === "string")
    tracker.ended(sessionID);
  else if (heartbeatEvents.has(type) && typeof sessionID === "string")
    tracker.heartbeat(sessionID);
  else if (type === "session.status" && typeof sessionID === "string") {
    if (data.status?.type === "idle") tracker.ended(sessionID);
    else tracker.started(sessionID);
  } else if (
    type === "form.created" &&
    typeof data?.form?.id === "string" &&
    typeof data.form.sessionID === "string"
  )
    tracker.waitStarted(`form:${data.form.id}`, data.form.sessionID);
  else if (
    (type === "form.replied" || type === "form.cancelled") &&
    typeof data?.id === "string"
  )
    tracker.waitEnded(`form:${data.id}`);
  else if (
    type === "permission.asked" &&
    typeof data?.id === "string" &&
    typeof sessionID === "string"
  )
    tracker.waitStarted(`permission:${data.id}`, sessionID);
  else if (type === "permission.replied" && typeof data?.requestID === "string")
    tracker.waitEnded(`permission:${data.requestID}`);
  else if (
    type === "session.shell.started" &&
    typeof data?.shell?.id === "string" &&
    typeof sessionID === "string"
  )
    tracker.shellStarted(data.shell.id, sessionID);
  else if (
    type === "session.shell.ended" &&
    typeof data?.shell?.id === "string"
  )
    tracker.shellEnded(data.shell.id);
  else if (
    type === "session.tool.input.started" &&
    data?.name === "pty_spawn" &&
    typeof sessionID === "string" &&
    typeof data?.id === "string"
  )
    tracker.ptyToolStarted?.(sessionID, data.id);
  else if (
    type === "session.tool.failed" &&
    typeof sessionID === "string" &&
    typeof data?.id === "string"
  )
    tracker.ptyToolEnded?.(sessionID, data.id);
  else if (
    (type === "pty.created" || type === "pty.updated") &&
    typeof data?.info?.id === "string"
  ) {
    if (data.info.status === "running")
      tracker.terminalStarted(`core:${data.info.id}`, data.info.pid);
    else tracker.terminalEnded(`core:${data.info.id}`);
  } else if (
    (type === "pty.exited" || type === "pty.deleted") &&
    typeof data?.id === "string"
  )
    tracker.terminalEnded(`core:${data.id}`);
  else if (
    (type === "persistent-pty.added" || type === "persistent-pty.updated") &&
    typeof data?.terminal?.id === "string"
  ) {
    if (data.terminal.status === "running")
      tracker.terminalStarted(
        `persistent:${data.terminal.id}`,
        data.terminal.pid,
      );
    else tracker.terminalEnded(`persistent:${data.terminal.id}`);
  } else if (
    type === "persistent-pty.removed" &&
    typeof data?.ptyID === "string"
  )
    tracker.terminalEnded(`persistent:${data.ptyID}`);
  else if (
    type === "session.tool.success" &&
    typeof sessionID === "string" &&
    typeof data?.id === "string" &&
    tracker.ptyToolEnded?.(sessionID, data.id)
  ) {
    const terminal = parsePtySpawn(data?.content);
    if (terminal) tracker.terminalStarted(terminal.id, terminal.pid);
  }
}

function createHold(backends) {
  let active = false;
  return {
    set(value) {
      if (value === active) return;
      active = value;
      for (const backend of backends)
        if (value) backend.start();
        else backend.stop();
    },
    tick() {
      for (const backend of backends) backend.tick?.();
    },
    dispose() {
      if (active) {
        active = false;
        for (const backend of backends) backend.stop();
      }
      for (const backend of backends) backend.dispose?.();
    },
  };
}

function createCaffeinate(log) {
  let child;
  let wanted = false;
  const launch = () => {
    const current = spawn(
      "/usr/bin/caffeinate",
      ["-i", "-s", "-w", String(process.pid)],
      { stdio: "ignore" },
    );
    child = current;
    current.once("error", (error) => {
      if (child === current) child = undefined;
      log("warn", `caffeinate unavailable: ${error.message}`);
    });
    current.once("exit", (code) => {
      if (child !== current) return;
      child = undefined;
      if (wanted) log("warn", `caffeinate exited with code ${code}`);
    });
  };
  return {
    start() {
      wanted = true;
      if (!child) launch();
    },
    stop() {
      wanted = false;
      const current = child;
      child = undefined;
      current?.kill();
    },
    tick() {
      if (wanted && !child) launch();
    },
  };
}

function pmsetOutput(...args) {
  const result = spawnSync("/usr/bin/pmset", args, { encoding: "utf8" });
  if (result.status !== 0) return;
  return result.stdout ?? "";
}

function sleepDisabled() {
  const output = pmsetOutput("-g");
  if (output === undefined) return;
  return disabledSetting.test(output);
}

function disableSleep(value) {
  return (
    spawnSync("/usr/bin/sudo", [
      "-n",
      "/usr/bin/pmset",
      "-a",
      "disablesleep",
      String(value),
    ]).status === 0
  );
}

function bootID() {
  return (
    spawnSync("/usr/sbin/sysctl", ["-n", "kern.bootsessionuuid"], {
      encoding: "utf8",
    }).stdout?.trim() ?? ""
  );
}

function parseOwner(value) {
  const fields = value.split("\t");
  if (fields.length !== 3 && fields.length !== 4) return;
  const [token, rawPid, boot, start] = fields;
  const pid = Number(rawPid);
  if (!token || !boot || !Number.isSafeInteger(pid) || pid <= 0) return;
  return { token, pid, boot, start: start || undefined };
}

function readOwner(log) {
  try {
    return readFileSync(ownerFile, "utf8");
  } catch (error) {
    if (error.code !== "ENOENT")
      log("warn", `cannot read lid-sleep owner: ${error.message}`);
  }
}

function removeOwner(value, log) {
  try {
    if (readFileSync(ownerFile, "utf8") === value)
      rmSync(ownerFile, { force: true });
  } catch (error) {
    if (error.code !== "ENOENT")
      log("warn", `cannot remove lid-sleep owner: ${error.message}`);
  }
}

function ownerMatches(value, log) {
  try {
    return readFileSync(ownerFile, "utf8") === value;
  } catch (error) {
    if (error.code === "ENOENT") return false;
    log("warn", `cannot verify lid-sleep ownership: ${error.message}`);
  }
}

function createPmset(log) {
  const currentBoot = bootID();
  const currentStart = processStart(process.pid);
  let allowed;
  let wanted = false;
  let suppressed = false;
  let owned;
  let watchdog;
  let startedAt = 0;
  let bootWarningLogged = false;
  let limitation;

  const recover = () => {
    const value = readOwner(log);
    if (!value) return true;
    if (!currentBoot) {
      if (!bootWarningLogged) {
        bootWarningLogged = true;
        log(
          "warn",
          "cannot verify the boot identity; leaving system sleep unchanged",
        );
      }
      return false;
    }
    const owner = parseOwner(value);
    if (!owner) {
      log(
        "warn",
        "invalid lid-sleep owner file; leaving system sleep unchanged",
      );
      return false;
    }
    if (owner.boot === currentBoot && processAlive(owner.pid)) {
      if (!owner.start) return false;
      const start = processStart(owner.pid);
      if (start === undefined || start === owner.start) return false;
    }
    const disabled = sleepDisabled();
    if (disabled === undefined) {
      log("warn", "cannot inspect the current lid-sleep setting");
      return false;
    }
    if (disabled && !disableSleep(0)) {
      log("warn", "failed to restore sleep from a stale OpenCode hold");
      return false;
    }
    removeOwner(value, log);
    log("info", "restored sleep from a stale OpenCode hold");
    return true;
  };

  const stopWatchdog = () => {
    const current = watchdog;
    watchdog = undefined;
    if (!current?.pid) return;
    try {
      process.kill(-current.pid, "SIGTERM");
    } catch {}
  };

  const release = (reason) => {
    if (!owned) return true;
    const value = owned;
    const matches = ownerMatches(value, log);
    if (matches === undefined) return false;
    if (!matches) {
      owned = undefined;
      stopWatchdog();
      if (sleepDisabled())
        log(
          "warn",
          "lid-sleep ownership changed; leaving system sleep unchanged",
        );
      return false;
    }
    if (!disableSleep(0)) {
      log("warn", `failed to restore lid sleep (${reason})`);
      return false;
    }
    owned = undefined;
    stopWatchdog();
    removeOwner(value, log);
    log("info", `lid sleep restored (${reason})`);
    return true;
  };

  const launchWatchdog = (value) => {
    const script = [
      `process_start() { LC_ALL=C /bin/ps -p "$1" -o lstart= 2>/dev/null | /usr/bin/awk '{$1=$1; print}'; }`,
      "end=$(( $(/bin/date +%s) + $4 ))",
      'while kill -0 "$1" 2>/dev/null && [ "$(process_start "$1")" = "$5" ] && [ "$(/bin/date +%s)" -lt "$end" ]; do /bin/sleep 10; done',
      'if [ "$(/bin/cat "$2" 2>/dev/null)" = "$3" ]; then /usr/bin/sudo -n /usr/bin/pmset -a disablesleep 0 && /bin/rm -f -- "$2"; fi',
    ].join("; ");
    const current = spawn(
      "/bin/sh",
      [
        "-c",
        script,
        "opencode-awake-watchdog",
        String(process.pid),
        ownerFile,
        value,
        String(Math.round(lidMaxMs / 1000)),
        currentStart,
      ],
      { detached: true, stdio: "ignore" },
    );
    watchdog = current;
    current.once("error", (error) => {
      if (watchdog !== current) return;
      watchdog = undefined;
      suppressed = true;
      limitation = "unavailable";
      log("warn", `lid-sleep watchdog unavailable: ${error.message}`);
      release("watchdog unavailable");
    });
    current.once("exit", () => {
      if (watchdog !== current) return;
      watchdog = undefined;
      if (owned !== value) return;
      const timedOut = Date.now() - startedAt >= lidMaxMs;
      suppressed = true;
      limitation = timedOut ? "time-limit" : "unavailable";
      if (!timedOut) log("warn", "lid-sleep watchdog exited unexpectedly");
      release(timedOut ? "time limit" : "watchdog exited");
    });
    current.unref();
  };

  const acquire = () => {
    if (owned || suppressed || !wanted) return;
    limitation = undefined;
    if (!currentBoot || !currentStart) {
      suppressed = true;
      limitation = "unavailable";
      if (!bootWarningLogged) {
        bootWarningLogged = true;
        log(
          "warn",
          "cannot verify the process identity; lid sleep remains enabled",
        );
      }
      return;
    }
    if (allowed === undefined) {
      allowed = [0, 1].every(
        (value) =>
          spawnSync("/usr/bin/sudo", [
            "-n",
            "-l",
            "/usr/bin/pmset",
            "-a",
            "disablesleep",
            String(value),
          ]).status === 0,
      );
      if (!allowed)
        log(
          "warn",
          "closing the lid will sleep this Mac because pmset permission is unavailable",
        );
    }
    if (!allowed) {
      limitation = "permission-unavailable";
      return;
    }
    if (!recover()) {
      limitation = "unavailable";
      return;
    }
    const disabled = sleepDisabled();
    if (disabled === undefined) {
      limitation = "unavailable";
      log("warn", "cannot inspect the current lid-sleep setting");
      return;
    }
    if (disabled) return;
    const value = `${randomUUID()}\t${process.pid}\t${currentBoot}\t${currentStart}`;
    try {
      mkdirSync(dirname(ownerFile), { recursive: true, mode: 0o700 });
      writeFileSync(ownerFile, value, { flag: "wx", mode: 0o600 });
    } catch (error) {
      if (error.code !== "EEXIST")
        log("warn", `cannot claim lid-sleep ownership: ${error.message}`);
      limitation = "unavailable";
      return;
    }
    const claimedState = sleepDisabled();
    if (claimedState === undefined) {
      removeOwner(value, log);
      limitation = "unavailable";
      log("warn", "cannot inspect the claimed lid-sleep setting");
      return;
    }
    if (claimedState) {
      removeOwner(value, log);
      return;
    }
    owned = value;
    limitation = undefined;
    startedAt = Date.now();
    launchWatchdog(value);
    if (!disableSleep(1)) {
      limitation = "unavailable";
      log("warn", "failed to disable lid sleep");
      release("failed to disable lid sleep");
      return;
    }
    log("info", "lid sleep disabled while OpenCode works");
  };

  recover();
  const exitHandler = () => release("OpenCode exited");
  process.once("exit", exitHandler);

  return {
    start() {
      wanted = true;
      suppressed = false;
      acquire();
    },
    stop() {
      wanted = false;
      suppressed = false;
      if (release("OpenCode is waiting or idle")) limitation = undefined;
    },
    tick() {
      if (!wanted) {
        if (owned) release("OpenCode is waiting or idle");
        return;
      }
      if (suppressed) {
        if (owned) release("retry after failed lid-sleep restoration");
        return;
      }
      if (!owned) return acquire();
      if (Date.now() - startedAt > lidMaxMs) {
        suppressed = true;
        limitation = "time-limit";
        release("time limit");
        return;
      }
      const battery = pmsetOutput("-g", "batt");
      if (battery === undefined) {
        suppressed = true;
        limitation = "unavailable";
        release("battery status unavailable");
        return;
      }
      const percent = Number(battery.match(/(\d+)%/)?.[1]);
      if (
        battery.includes("'Battery Power'") &&
        Number.isFinite(percent) &&
        percent < lidMinBattery
      ) {
        suppressed = true;
        limitation = "battery-limit";
        release(`battery at ${percent}%`);
      }
    },
    async status() {
      const { stdout } = await readPmset("/usr/bin/pmset", ["-g"]);
      return {
        blocked: disabledSetting.test(stdout),
        owned: Boolean(owned),
        limitation,
      };
    },
    dispose() {
      wanted = false;
      release("plugin unloaded");
      if (!owned) process.off("exit", exitHandler);
    },
  };
}

export function sleepStatus(activity, lid) {
  if (lid.blocked)
    return {
      state: "blocked",
      reason: !lid.owned
        ? "external"
        : activity.activeCount > 0
          ? "active"
          : "release-pending",
      activeCount: activity.activeCount,
    };
  if (activity.activeCount > 0)
    return {
      state: "allowed",
      reason: lid.limitation ?? "unavailable",
      activeCount: activity.activeCount,
    };
  return {
    state: "allowed",
    reason: activity.waitingCount > 0 ? "waiting" : "idle",
    activeCount: 0,
  };
}

function createShared(log, snapshot) {
  const pmset = createPmset(log);
  const hold = createHold([createCaffeinate(log), pmset]);
  const tracker = createTracker((active) => hold.set(active));
  if (snapshot) tracker.hydrate(snapshot.sessionIDs, snapshot.pendingWaits);
  const timer = setInterval(() => {
    tracker.sweep();
    hold.tick();
  }, tickMs);
  timer.unref();
  return {
    version: sharedVersion,
    tracker,
    refs: 0,
    async status() {
      const lid = await pmset.status();
      return sleepStatus(tracker.status(), lid);
    },
    stop() {
      clearInterval(timer);
      tracker.clear();
      hold.dispose();
    },
  };
}

function start(log, snapshot) {
  let shared = registry[sharedKey];
  if (shared?.version !== sharedVersion && snapshot) {
    shared?.stop();
    shared = createShared(log, snapshot);
    registry[sharedKey] = shared;
  }
  shared ??= registry[sharedKey] = createShared(log, snapshot);
  shared.refs++;
  return {
    tracker: shared.tracker,
    status: () => shared.status(),
    stop() {
      shared.refs--;
      if (shared.refs > 0) return;
      shared.stop();
      if (registry[sharedKey] === shared) delete registry[sharedKey];
    },
  };
}

async function activeSnapshot(ctx, log) {
  let sessionIDs;
  try {
    if (typeof ctx.session?.active === "function") {
      const active = await ctx.session.active();
      sessionIDs = Object.keys(active);
    } else if (typeof ctx.session?.list === "function") {
      const page = await ctx.session.list({ limit: 1_000, order: "desc" });
      const sessions = Array.isArray(page) ? page : page.data;
      sessionIDs = sessions
        .filter(
          (session) =>
            Number.isSafeInteger(session.time?.busy) &&
            session.time.busy > (session.time.idle ?? -1),
        )
        .map((session) => session.id);
    } else return;
  } catch (error) {
    log("warn", `cannot read active sessions during reload: ${String(error)}`);
    return;
  }
  const pendingWaits = [];
  await Promise.all(
    sessionIDs.map(async (sessionID) => {
      if (typeof ctx.session?.form?.list === "function") {
        try {
          const forms = await ctx.session.form.list({ sessionID });
          for (const form of forms)
            pendingWaits.push([`form:${form.id}`, sessionID]);
        } catch (error) {
          log(
            "warn",
            `cannot read pending forms during reload: ${String(error)}`,
          );
        }
      }
      if (typeof ctx.permission?.list === "function") {
        try {
          const permissions = await ctx.permission.list({ sessionID });
          for (const permission of permissions)
            pendingWaits.push([`permission:${permission.id}`, sessionID]);
        } catch (error) {
          log(
            "warn",
            `cannot read pending permissions during reload: ${String(error)}`,
          );
        }
      }
    }),
  );
  return { sessionIDs, pendingWaits };
}

export default {
  id: "local.awake",
  async setup(ctx) {
    if (process.platform !== "darwin") return;
    const log = (level, message) => console[level](`[local.awake] ${message}`);
    const shared = registry[sharedKey];
    const snapshot =
      shared?.version === sharedVersion
        ? undefined
        : await activeSnapshot(ctx, log);
    const awake = start(log, snapshot);
    let registration;
    try {
      const { Rpc } = await import("@opencode/plugin/rpc");
      registration = await ctx.rpc.register(Rpc.define(awakeRpcDefinition), {
        status: async () => awake.status(),
      });
    } catch (error) {
      log("warn", `status RPC unavailable: ${String(error)}`);
    }
    const controller = new AbortController();
    void (async () => {
      try {
        for await (const event of ctx.event.subscribe({
          types: eventTypes,
          signal: controller.signal,
        }))
          applyEvent(awake.tracker, event);
      } catch (error) {
        if (!controller.signal.aborted)
          log("warn", `event stream closed: ${String(error)}`);
      }
    })();
    return async () => {
      controller.abort();
      try {
        await registration?.dispose();
      } finally {
        awake.stop();
      }
    };
  },
};
