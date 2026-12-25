#!/usr/bin/env python3
import hashlib
import json
import os
import shutil
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen

MODEL = "whisper-large-v3-turbo"
REPOSITORY = f"handy-computer/{MODEL}-gguf"
FILENAME = f"{MODEL}-Q8_0.gguf"
REVISION = "18ada752005f5fddef499256f9a458d0b37a203a"
SHA256 = "257aa7ec9121c22c167d5e2c49e3e76b4ba0e6e27ebc13074eba0a80f8190220"


def data_root():
    if sys.platform == "darwin":
        if Path("/Applications/Handy.app").is_dir():
            return Path.home() / "Library/Application Support"
    elif sys.platform == "win32":
        for root in ("LOCALAPPDATA", "ProgramFiles"):
            if (Path(os.environ[root]) / "Handy/handy.exe").is_file():
                return Path(os.environ["APPDATA"])
    elif sys.platform == "linux" and shutil.which("handy"):
        return Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
    return None


def verify_model(path):
    digest = hashlib.sha256()
    with path.open("rb") as model:
        while chunk := model.read(1_000_000):
            digest.update(chunk)
    if digest.hexdigest() != SHA256:
        raise ValueError(f"Incorrect Handy model checksum: {path.name}")


def install_model(directory):
    directory.mkdir(parents=True, exist_ok=True)
    target = directory / FILENAME
    if target.exists():
        verify_model(target)
        return

    url = f"https://huggingface.co/{REPOSITORY}/resolve/{REVISION}/{FILENAME}"
    with TemporaryDirectory(dir=directory) as tmp:
        print("[chezmoi] Downloading Handy Whisper Large v3 Turbo (886 MB)")
        source = Path(tmp) / target.name
        with urlopen(url, timeout=90) as response, source.open("wb") as out:
            shutil.copyfileobj(response, out)
        verify_model(source)
        try:
            os.link(source, target)
        except FileExistsError:
            verify_model(target)


def settings():
    options = {
        "selected_model": f"{REPOSITORY}/{FILENAME}",
        "selected_language": "auto",
        "spoken_languages": ["ru", "en"],
        "translate_to_english": False,
        "model_unload_timeout": "min15",
        "autostart_enabled": True,
        "start_hidden": True,
        "auto_submit": False,
        "post_process_enabled": False,
        "shortcut_activation": "toggle",
    }
    if sys.platform == "linux":
        options.update(
            keyboard_implementation="none",
            paste_method="direct",
            typing_tool="kwtype",
        )
    else:
        options["overlay_style"] = "minimal"
        options["keyboard_implementation"] = "tauri"
        options["bindings"] = {
            "transcribe": {
                "id": "transcribe",
                "name": "Transcribe",
                "description": "Converts your speech into text.",
                "default_binding": "ctrl+alt+space",
                "current_binding": "ctrl+alt+space",
            }
        }
    return options


def main():
    root = data_root()
    if root is None:
        return
    directory = root / "com.pais.handy"
    store = directory / "settings_store.json"
    if not store.exists():
        install_model(directory / "models")
        with TemporaryDirectory(dir=directory) as tmp:
            source = Path(tmp) / store.name
            with source.open("w", encoding="utf-8") as file:
                json.dump({"settings": settings()}, file, indent=2)
            try:
                os.link(source, store)
            except FileExistsError:
                if not store.is_file():
                    raise


if __name__ == "__main__":
    main()
