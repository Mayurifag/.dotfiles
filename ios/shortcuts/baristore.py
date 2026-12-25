import argparse
from pathlib import Path

from workflow import action, branch, compare, load, output, sign, token, trigger

HOME = "BariStore Home Refresh"
EXPIRY = "BariStore Expiry Alerts"
EQUALS = 4
CONTAINS = 99

CHECK = (
    "from pathlib import Path; import sys,time; "
    'sys.excepthook=lambda *args:print("BARI_CHECK_FAILED"); '
    'p=Path("baristore_last_success.txt"); '
    'print("DONE_TODAY" if p.exists() and p.read_text().strip()==time.strftime("%Y-%m-%d") '
    'else "BARI_REFRESH_DUE")'
)
RECORD = (
    'from pathlib import Path; import time; Path("baristore_last_success.txt")'
    '.write_text(time.strftime("%Y-%m-%d"))'
)
ALERTS = (
    "import os,json,time,math,sys",
    "from pathlib import Path",
    (
        'sys.excepthook=lambda kind,error,trace:print("BariStore expiry check failed: "'
        '+kind.__name__+". Open BariStore and check My Apps.")'
    ),
    'root=Path(os.environ.get("BARISTORE_HOME") or Path.home()/"Documents"/".baristore")',
    'apps=json.loads((root/"installed.json").read_text())',
    'cache=Path("baristore_expiry_notices.json")',
    "seen=json.loads(cache.read_text()) if cache.is_file() else {}",
    "now=time.time()",
    (
        'items=[(a["bundle_id"],a.get("name") or a["bundle_id"],a["expires"]) '
        'for a in apps if a.get("expires",0)>now]'
    ),
    "due={key:(name,expiry,math.ceil((expiry-now)/86400)) for key,name,expiry in items}",
    "active={key:[e,d] for key,(n,e,d) in due.items() if d in (5,3,1)}",
    (
        'lines=[("%s: %s left (expires %s)"%(n,"1 day or less" if d==1 else str(d)+" days",'
        'time.strftime("%b %d, %H:%M",time.localtime(e)))) for key,(n,e,d) in '
        "sorted(due.items(),key=lambda item:item[1][1]) if key in active and seen.get(key)!=active[key]]"
    ),
    'temp=cache.with_suffix(".tmp")',
    "active!=seen and (temp.write_text(json.dumps(active)),temp.replace(cache))",
    'print(chr(10).join(lines) if lines else "BARI_NO_ALERTS",end="")',
)


def python_command(*lines):
    code = "; ".join(lines)
    if "'" in code or "\n" in code:
        raise ValueError("Use one line and double quotes inside the a-Shell command")
    return f"python3 -c '{code}'"


def short_command(code, *, keep_going):
    return action(
        "AsheKube.app.a-Shell.ExecuteCommandIntent",
        command=python_command(code),
        openWindow="close",
        ShowWhenRun=False,
        keepGoing=keep_going,
    )


def long_command(command):
    text = action("gettext", WFTextActionText=command)
    run = action(
        "AsheKube.app.a-Shell-mini.ExecuteLongCommandIntent",
        AppIntentDescriptor={
            "TeamIdentifier": "VG8Z23C8YL",
            "BundleIdentifier": "AsheKube.app.a-Shell",
            "Name": "a-Shell",
            "AppIntentIdentifier": "ExecuteLongCommandIntent",
        },
        command=token(output(text, "Text")),
        keepGoing=True,
    )
    return text, run


def notify(title, body):
    return action(
        "notification",
        WFNotificationActionTitle=title,
        WFNotificationActionBody=body,
        WFNotificationActionSound=False,
    )


def home_refresh(live):
    (ssid,) = [
        t["WFTriggerSerializedParameters"]["WFNetworks"]
        for t in live["WFWorkflowTriggers"]
        if t["WFTriggerIdentifier"] == "WFWifiTrigger"
    ]
    (vpn,) = [
        a["WFWorkflowActionParameters"]["WFVPN"]
        for a in live["WFWorkflowActions"]
        if a["WFWorkflowActionIdentifier"] == "is.workflow.actions.vpn.set"
        and "WFVPNOperation" not in a["WFWorkflowActionParameters"]
    ]
    if not isinstance(ssid, str) or not ssid or not vpn:
        raise ValueError("Check the Wi-Fi trigger and VPN selection on the iPhone")

    def disconnect():
        return action("vpn.set", WFVPN=vpn, WFVPNOperation="Disconnect")

    def require_home_charging(*, connected):
        def stop():
            return [disconnect(), action("exit")] if connected else [action("exit")]

        power = action("getbatterylevel", Subject="Is Charging")
        wifi = action(
            "getwifi", WFNetworkDetailsNetwork="Wi-Fi", WFWiFiDetail="Network Name"
        )
        yield power
        yield from branch(output(power, "Battery Status"), EQUALS, 1, [], stop())
        yield wifi
        yield from branch(output(wifi, "Network Details"), EQUALS, ssid, [], stop())

    check = short_command(CHECK, keep_going=True)
    state = output(check, "output")
    text, run = long_command("baristore refresh --progress")
    result = output(run, "Execute Long Command")
    actions = [
        *require_home_charging(connected=False),
        check,
        *branch(state, CONTAINS, "DONE_TODAY", [action("exit")]),
        *branch(
            state,
            CONTAINS,
            "BARI_REFRESH_DUE",
            [],
            [
                notify(
                    "BariStore refresh skipped",
                    "Could not check the last refresh date.",
                ),
                action("exit"),
            ],
        ),
        action("vpn.set", WFVPN=vpn),
        action("delay", WFDelayTime=3.0),
        *require_home_charging(connected=True),
        text,
        run,
        disconnect(),
        *branch(
            result,
            CONTAINS,
            "STATUS: COMPLETED",
            [short_command(RECORD, keep_going=False)],
            [notify("BariStore refresh failed", token(result))],
        ),
    ]
    return actions, [
        trigger("WFPlugInTrigger"),
        trigger("WFWifiTrigger", WFNetworks=ssid),
    ]


def expiry_alerts():
    text, run = long_command(python_command(*ALERTS))
    result = output(run, "Execute Long Command")
    actions = [
        text,
        run,
        *branch(
            result,
            EQUALS,
            "BARI_NO_ALERTS",
            [action("exit")],
            [notify("BariStore · App expiry", token(result))],
        ),
    ]
    daily = trigger(
        "WFTimeOfDayTrigger",
        WFTimeEvent="time",
        WFTimeComponents={"hour": 10, "minute": 0},
        WFRecurrence={"frequency": 3, "interval": 1},
    )
    daily["WFTriggerMinimumClientVersion"] = 5114
    return actions, [daily]


def main():
    parser = argparse.ArgumentParser(
        description="Compare BariStore source with the Mac library."
    )
    names = {"home": HOME, "expiry": EXPIRY}
    parser.add_argument("shortcut", choices=names, nargs="?")
    parser.add_argument(
        "--sign-into", type=Path, help="Sign one shortcut into a private directory"
    )
    args = parser.parse_args()
    if args.sign_into and not args.shortcut:
        parser.error("Choose home or expiry to sign")
    changed = False
    for name in [names[args.shortcut]] if args.shortcut else names.values():
        live = load(name)
        actions, triggers = home_refresh(live) if name == HOME else expiry_alerts()
        built = {**live, "WFWorkflowActions": actions, "WFWorkflowTriggers": triggers}
        changed |= compare(live, built)
        if args.sign_into:
            sign(built, args.sign_into)
    return int(changed and not args.sign_into)


if __name__ == "__main__":
    raise SystemExit(main())
