import hashlib
import os
import platform
import shutil
import subprocess
import tomllib
from pathlib import Path
from tempfile import TemporaryDirectory


def verify(path, expected):
    with path.open("rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != expected:
            raise ValueError(f"SHA-256 mismatch: {path.name}")


def install():
    with (Path(__file__).resolve().parents[1] / ".chezmoidata.toml").open("rb") as file:
        config = tomllib.load(file)
    model = config["aiModels"]["tinyLocal"]
    runtime = config["llamaCpp"]
    version = runtime["version"]
    system = platform.system()
    target = {
        ("Darwin", "arm64"): "macos-arm64",
        ("Linux", "x86_64"): "ubuntu-vulkan-x64",
        ("Windows", "amd64"): "win-vulkan-x64",
    }.get((system, platform.machine().lower()))
    if not target:
        raise SystemExit("No tiny-local runtime configured for this platform")
    root = Path.home() / ".local/share/tiny-local"
    root.mkdir(mode=0o700, parents=True, exist_ok=True)
    binary = root / f"llama-{version}"
    server = "llama-server.exe" if system == "Windows" else "llama-server"
    weights = root / f"{model['sha256']}.gguf"
    with TemporaryDirectory(dir=root) as directory:
        staging = Path(directory)
        if not binary.exists():
            ext = "zip" if system == "Windows" else "tar.gz"
            archive = staging / f"llama-{version}-bin-{target}.{ext}"
            subprocess.run(
                [
                    "gh",
                    "release",
                    "download",
                    version,
                    "-R",
                    "ggml-org/llama.cpp",
                    "-p",
                    archive.name,
                    "-O",
                    archive,
                ],
                check=True,
            )
            verify(archive, runtime[target])
            unpacked = staging / "unpacked"
            shutil.unpack_archive(archive, unpacked)
            (entry,) = unpacked.rglob(server)
            entry.parent.rename(binary)
        entry = binary / server
        if (
            not entry.is_file()
            or not entry.stat().st_size
            or not os.access(entry, os.X_OK)
        ):
            raise ValueError(f"Missing, empty or non-executable server: {entry}")
        if not weights.exists():
            download = staging / weights.name
            subprocess.run(["curl", "-fL", "-o", download, model["url"]], check=True)
            verify(download, model["sha256"])
            download.rename(weights)
        else:
            verify(weights, model["sha256"])


if __name__ == "__main__":
    install()
