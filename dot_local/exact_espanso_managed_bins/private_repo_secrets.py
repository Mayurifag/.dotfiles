import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path


def git_directory(path):
    result = subprocess.run(
        ["git", "rev-parse", "--absolute-git-dir"],
        cwd=path,
        capture_output=True,
        check=False,
    )
    if result.returncode == 0:
        return Path(os.fsdecode(result.stdout.removesuffix(b"\n")))
    directory = Path(path).absolute()
    if "GIT_DIR" in os.environ or any(
        (parent / ".git").exists(follow_symlinks=False)
        for parent in (directory, *directory.parents)
    ):
        raise ValueError(f"cannot determine Git directory for {path}")
    return None


def ejson_files(in_repo):
    if not in_repo:
        return (path for path in Path(".").rglob("*.ejson") if ".git" not in path.parts)
    paths = subprocess.check_output(
        [
            "git",
            "--no-literal-pathspecs",
            "ls-files",
            "-z",
            "--cached",
            "--others",
            "--exclude-standard",
            "--",
            ":(glob)**/*.ejson",
        ]
    )
    return (Path(os.fsdecode(name)) for name in paths.split(b"\0") if name)


def check_keys(obj):
    if "_private_key" in obj:
        raise ValueError("EJSON must not contain _private_key")


def check_path(path):
    if path.is_symlink() or any(
        parent.is_symlink() or parent.is_junction() for parent in path.parents
    ):
        raise ValueError(f"refusing to replace symlink: {path}")


def transform(path, decrypt, git_dir):
    check_path(path)
    if not path.exists():
        return False
    original = path.read_bytes()
    if decrypt and b"EJ[1:" not in original and b"EJ[2:" not in original:
        return False
    staging = git_dir or git_directory(path.parent) or path.parent
    with tempfile.TemporaryDirectory(dir=staging) as directory:
        pending = Path(directory) / "pending.ejson"
        if decrypt:
            with pending.open("xb") as output:
                subprocess.run(
                    ["ejson", "decrypt", path.absolute()],
                    stdout=output,
                    stderr=subprocess.DEVNULL,
                    check=True,
                )
            pending.chmod(0o600)
        else:
            json.loads(original, object_hook=check_keys)
            pending.write_bytes(original)
            subprocess.run(
                ["ejson", "encrypt", pending.absolute()],
                capture_output=True,
                check=True,
            )
            pending.chmod(path.stat().st_mode & 0o777)
        if not pending.stat().st_size:
            raise ValueError("empty ejson output")
        if pending.read_bytes() == original:
            return False
        check_path(path)
        if path.read_bytes() != original:
            raise ValueError("file changed while processing")
        pending.replace(path)
    return True


def git_crypt(decrypt):
    attrs = Path(".gitattributes")
    if not Path(".git-crypt").exists() and not (
        attrs.is_file() and b"filter=git-crypt" in attrs.read_bytes()
    ):
        return False
    result = subprocess.run(
        ["git", "config", "--get", "filter.git-crypt.smudge"],
        capture_output=True,
        check=False,
    )
    if result.returncode not in (0, 1):
        raise ValueError("cannot determine git-crypt state")
    if bool(result.stdout.strip()) == decrypt:
        return False
    action = "unlock" if decrypt else "lock"
    shim = Path(__file__).with_name("git-crypt.cmd")
    command = shim if os.name == "nt" and shim.is_file() else "git-crypt"
    subprocess.run([command, action], check=True)
    print(f"git-crypt {action}ed")
    return True


def main(decrypt):
    command = "dec" if decrypt else "enc"
    action = "decrypt" if decrypt else "encrypt"
    changed = False
    failed = False
    try:
        git_dir = git_directory(".")
        for path in ejson_files(git_dir is not None):
            try:
                if transform(path, decrypt, git_dir):
                    print(f"{command}: {action}ed {path}")
                    changed = True
            except (
                OSError,
                ValueError,
                RecursionError,
                subprocess.CalledProcessError,
            ) as error:
                print(f"{command}: failed {path}: {error}", file=sys.stderr)
                failed = True
        if not failed and git_dir is not None and git_crypt(decrypt):
            changed = True
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"{command}: {error}", file=sys.stderr)
        return 1
    if not changed and not failed:
        print(f"{command}: nothing to {action}")
    return int(failed)
