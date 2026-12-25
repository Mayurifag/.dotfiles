import plistlib
import sqlite3
import subprocess
from contextlib import closing
from itertools import zip_longest
from pathlib import Path
from tempfile import TemporaryDirectory
from uuid import uuid4


def uid():
    return str(uuid4()).upper()


def action(name, **params):
    if name not in ("exit", "delay", "conditional"):
        params["UUID"] = uid()
    if not name.startswith("AsheKube."):
        name = "is.workflow.actions." + name
    return {"WFWorkflowActionIdentifier": name, "WFWorkflowActionParameters": params}


def trigger(name, **params):
    return {
        "WFTriggerIdentifier": name,
        "WFTriggerUUID": uid(),
        "WFTriggerSerializedParameters": params,
    }


def output(source, name):
    return {
        "Type": "ActionOutput",
        "OutputName": name,
        "OutputUUID": source["WFWorkflowActionParameters"]["UUID"],
    }


def token(ref):
    return {
        "WFSerializationType": "WFTextTokenString",
        "Value": {"string": "\ufffc", "attachmentsByRange": {"{0, 1}": ref}},
    }


def branch(ref, condition, expected, yes, no=None):
    group = uid()
    if isinstance(expected, int):
        ref["Aggrandizements"] = [
            {
                "Type": "WFCoercionVariableAggrandizement",
                "CoercionItemClass": "WFNumberContentItem",
            }
        ]
        value = {"WFNumberValue": str(expected)}
    else:
        value = {"WFConditionalActionString": expected}
    yield action(
        "conditional",
        GroupingIdentifier=group,
        WFControlFlowMode=0,
        WFInput={
            "Type": "Variable",
            "Variable": {"Value": ref, "WFSerializationType": "WFTextTokenAttachment"},
        },
        WFCondition=condition,
        **value,
    )
    yield from yes
    if no is not None:
        yield action("conditional", GroupingIdentifier=group, WFControlFlowMode=1)
        yield from no
    yield action(
        "conditional", GroupingIdentifier=group, WFControlFlowMode=2, UUID=uid()
    )


def load(name):
    path = Path.home() / "Library/Shortcuts/Shortcuts.sqlite"
    with closing(sqlite3.connect(path.as_uri() + "?mode=ro", uri=True)) as db:
        db.execute("BEGIN")
        rows = db.execute(
            """SELECT s.z_pk, a.zdata, s.zinputclassesdata, s.zminimumclientversion,
                      s.zlastmigratedclientversion, i.zbackgroundcolorvalue, i.zglyphnumber
               FROM zshortcut s JOIN zshortcutactions a ON a.z_pk=s.zactions
               JOIN zshortcuticon i ON i.z_pk=s.zicon
               WHERE s.zname=? AND coalesce(s.ztombstoned,0)=0""",
            (name,),
        ).fetchall()
        if len(rows) != 1:
            raise SystemExit(f"{name}: expected one synced shortcut, found {len(rows)}")
        key, actions, inputs, minimum, version, color, glyph = rows[0]
        triggers = db.execute(
            "SELECT zdata FROM zunifiedtrigger WHERE zshortcut=?", (key,)
        )
        return {
            "WFWorkflowName": name,
            "WFWorkflowActions": plistlib.loads(actions),
            "WFWorkflowTriggers": [plistlib.loads(data) for (data,) in triggers],
            "WFWorkflowIcon": {
                "WFWorkflowIconStartColor": color,
                "WFWorkflowIconGlyphNumber": glyph,
            },
            "WFWorkflowMinimumClientVersion": minimum,
            "WFWorkflowMinimumClientVersionString": str(minimum),
            "WFWorkflowClientVersion": version,
            "WFWorkflowInputContentItemClasses": plistlib.loads(inputs),
            "WFWorkflowOutputContentItemClasses": [],
            "WFWorkflowImportQuestions": [],
            "WFWorkflowTypes": [],
        }


def normalized(items):
    ids = {}

    def visit(value):
        if isinstance(value, list):
            return [visit(item) for item in value]
        if not isinstance(value, dict):
            return value
        result = {}
        for key, item in sorted(value.items()):
            if key in {"UUID", "OutputUUID", "GroupingIdentifier", "WFTriggerUUID"}:
                result[key] = ids.setdefault(item, len(ids))
            else:
                result[key] = visit(item)
        return result

    return visit(items)


def compare(live, built):
    differences = []
    for key in ("WFWorkflowActions", "WFWorkflowTriggers"):
        left, right = live[key], built[key]
        if key == "WFWorkflowTriggers":
            left = sorted(left, key=lambda t: t["WFTriggerIdentifier"])
            right = sorted(right, key=lambda t: t["WFTriggerIdentifier"])
        pairs = zip_longest(normalized(left), normalized(right))
        indexes = [str(i) for i, (a, b) in enumerate(pairs, 1) if a != b]
        if indexes:
            differences.append(f"{key} differ at {', '.join(indexes)}")
    print(live["WFWorkflowName"] + ": " + ("; ".join(differences) or "matches"))
    return bool(differences)


def sign(workflow, directory):
    destination = directory / (workflow["WFWorkflowName"] + ".shortcut")
    if not directory.is_dir() or directory.stat().st_mode & 0o077:
        raise SystemExit("Use a private output directory (mode 700)")
    with TemporaryDirectory(dir=directory) as tmp:
        raw = Path(tmp) / "source.shortcut"
        signed = Path(tmp) / "signed.shortcut"
        raw.write_bytes(plistlib.dumps(workflow, fmt=plistlib.FMT_BINARY))
        subprocess.run(
            [
                "shortcuts",
                "sign",
                "--mode",
                "people-who-know-me",
                "--input",
                raw,
                "--output",
                signed,
            ],
            check=True,
        )
        signed.chmod(0o600)
        destination.hardlink_to(signed)
    print(destination)
