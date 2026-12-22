import os
import re
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory


def sources():
    files = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"]
    )
    for name in os.fsdecode(files).split("\0"):
        path = Path(name)
        if path.is_file() and not path.is_symlink():
            yield path


def check(command, files, cwd=None):
    if files:
        result = subprocess.run(
            [*command, *(f"./{p}" for p in files)], cwd=cwd, check=False
        )
        if result.returncode:
            sys.exit(result.returncode)


def jsonlint():
    strict, comments = [], []
    for path in sources():
        if path.suffix == ".jsonc" or path == Path(".vscode/settings.json"):
            comments.append(path)
        elif path.suffix == ".json" and path != Path(
            "AppData/Roaming/marktext/modify_preferences.json"
        ):
            strict.append(path)
    check(["jsonlint", "--quiet"], strict)
    check(["jsonlint", "--quiet", "--comments", "--trailing-commas"], comments)


def pwshlint():
    files = [
        path
        for path in sources()
        if path.name.removesuffix(".tmpl").endswith((".ps1", ".psm1", "_ps1"))
    ]
    check(
        ["pwsh", "-NoProfile", "-NonInteractive", "-File", "makefiles/pwshlint.ps1"],
        files,
    )


def scripts(python):
    suffixes = (".py",) if python else (".sh", ".bash")
    interpreter = rb"python[0-9.]*" if python else rb"(?:ba|da|k)?sh"
    shebang = re.compile(rb"^#!.*[/ ]" + interpreter + rb"(?:\s|$)")
    for path in sources():
        if path.name.removesuffix(".tmpl").endswith(suffixes):
            yield path
        else:
            with path.open("rb") as file:
                if shebang.match(file.readline(256)):
                    yield path


def lint_scripts(python):
    command = (
        ["ruff", "check", "--no-fix", "--quiet"]
        if python
        else ["shellcheck", "-P", "SCRIPTDIR"]
    )
    plain, templates = [], []
    with TemporaryDirectory() as tmp:
        for path in scripts(python):
            if path.suffix != ".tmpl":
                plain.append(path)
                continue
            text = path.read_text(encoding="utf-8")
            if not python:
                text = re.sub(r"(?m)^[ \t]*{{[^}\n]*}}[ \t]*$", "", text)
                text = re.sub(r"^(\n+)(#![^\n]+)", r"\2\1", text)
                text = re.sub(
                    r"{{-?[ \t]*(?:if|else|end|range|with)\b[^}\n]*}}", "", text
                )
            target = Path(tmp, path)
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(
                re.sub(r"{{[^}\n]*}}", '"template"' if python else "template", text),
                encoding="utf-8",
                newline="\n",
            )
            target.chmod(path.stat().st_mode)
            templates.append(path)
        check(command, plain)
        check(command, templates, cwd=tmp)


if __name__ == "__main__":
    if sys.argv[1] == "jsonlint":
        jsonlint()
    elif sys.argv[1] == "pwshlint":
        pwshlint()
    elif sys.argv[1] in ("shellcheck", "ruff"):
        lint_scripts(sys.argv[1] == "ruff")
    else:
        sys.exit("Unknown lint target")
