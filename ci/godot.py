"""Install the pinned editor or build a clean, native export from runtime files."""
import argparse
import hashlib
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

VERSION = "4.7.2"
TAG = VERSION + "-stable"
PREFIX = "Godot_v" + TAG + "_"
DOWNLOAD = "https://github.com/godotengine/godot-builds/releases/download/" + TAG + "/"
ASSETS = {
    "Linux": ("linux.x86_64.zip", "cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4"),
    "Darwin": ("macos.universal.zip", "c58a24e31d720be9d62f60cb5627c4e695fb72f21b0cfe1bc9ccaa9a3b3ba63e"),
    "Windows": ("win64.exe.zip", "731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953"),
    "templates": ("export_templates.tpz", "f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011"),
}
ROOT = Path(__file__).resolve().parents[1]


def run(*args, **kwargs):
    return subprocess.run([str(arg) for arg in args], check=True, **kwargs)


def fetch(key, directory):
    suffix, expected = ASSETS[key]
    filename = PREFIX + suffix
    archive = directory / filename
    run("curl", "--fail", "--location", "--silent", "--show-error", "--retry", "3",
        "--output", archive, DOWNLOAD + filename)
    digest = hashlib.sha256()
    with archive.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    if digest.hexdigest() != expected:
        raise ValueError(f"SHA-256 mismatch for {filename}")
    return archive


def templates_dir(system):
    if system == "Windows":
        base = Path(os.environ["APPDATA"]) / "Godot"
    elif system == "Darwin":
        base = Path.home() / "Library/Application Support/Godot"
    else:
        base = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")) / "godot"
    return base / "export_templates" / (VERSION + ".stable")


def install():
    system = platform.system()
    location = Path(os.environ["RUNNER_TEMP"]) / "golf-godot"
    location.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        editor = fetch(system, Path(tmp))
        if system == "Darwin":
            run("ditto", "-x", "-k", editor, location)
            binary, = location.glob("*.app/Contents/MacOS/Godot")
        else:
            with zipfile.ZipFile(editor) as zipped:
                zipped.extractall(location)
            pattern = "*console.exe" if system == "Windows" else "*linux.x86_64"
            binary, = location.glob(pattern)
            binary.chmod(0o755)
        if system in {"Darwin", "Windows"} or os.getenv("IPA_EXPORT") == "1":
            archive = fetch("templates", Path(tmp))
            wanted = ["ios.zip"] if system != "Windows" else [
                f"windows_{mode}_x86_64{suffix}.exe"
                for mode in ("debug", "release") for suffix in ("", "_console")]
            template_dir = templates_dir(system)
            template_dir.mkdir(parents=True, exist_ok=True)
            with zipfile.ZipFile(archive) as zipped:
                for name in wanted + ["version.txt"]:
                    with zipped.open("templates/" + name) as src, (template_dir / name).open("wb") as dst:
                        shutil.copyfileobj(src, dst)
    result = run(binary, "--version", capture_output=True, text=True)
    if "4.7.2.stable.official.ed1daf0bf" not in result.stdout:
        raise RuntimeError("Unexpected Godot executable version: " + result.stdout)
    with open(os.environ["GITHUB_ENV"], "a", encoding="utf-8") as env_file:
        print(f"GODOT={binary}", file=env_file)


def checked_version():
    config = (ROOT / "project.godot").read_text(encoding="utf-8")
    return re.search(r'^config/version="(\d+\.\d+\.\d+)"$', config, re.MULTILINE).group(1)


def project_build():
    number = re.search(r'^config/build_number="([1-9][0-9]*)"$', (ROOT / "project.godot").read_text(), re.MULTILINE)
    if not number:
        raise ValueError("Invalid build number")
    return number[1]


def export(target, output):
    output = output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    godot = os.environ.get("GODOT", "godot")
    version = checked_version()
    build = os.environ.get("GOLF_BUILD", project_build())
    if not re.fullmatch(r"[1-9][0-9]*", build):
        raise ValueError("Build number must be a positive integer")
    with tempfile.TemporaryDirectory(prefix="golf-project-") as tmp:
        stage = Path(tmp)
        for folder in ("app", "content", "assets", "locales"):
            if (ROOT / folder).is_dir():
                shutil.copytree(ROOT / folder, stage / folder, ignore=shutil.ignore_patterns("*.import"))
        config = (ROOT / "project.godot").read_text(encoding="utf-8")
        config, count = re.subn(r'^config/build_number="[^"]*"$', f'config/build_number="{build}"',
                                config, flags=re.MULTILINE)
        if count != 1:
            raise ValueError("Expected application/config/build_number exactly once")
        if os.environ.get("GOLF_TEST") == "1":
            config = config.replace("config/test_metrics=false", "config/test_metrics=true")
        (stage / "project.godot").write_text(config, encoding="utf-8")
        name = "Windows Desktop" if target == "windows" else "iOS"
        settings = [
            "[preset.0]", f'name="{name}"', f'platform="{name}"', 'runnable=true',
            'export_filter="all_resources"', 'include_filter="*.json,*.csv"', 'exclude_filter=""',
            "", "[preset.0.options]"]
        if target == "windows":
            settings += ['binary_format/architecture="x86_64"', "binary_format/embed_pck=true",
                         "application/modify_resources=false", "debug/export_console_wrapper=0"]
            destination = output / "Golf.exe"
        else:
            team = os.environ.get("APPLE_TEAM_ID", "SIMULATOR0")
            bundle = os.environ.get("APPLE_BUNDLE_ID", "org.golfroguelite.probe")
            if not re.fullmatch(r"[A-Z0-9]{10}", team) or not re.fullmatch(r"[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+", bundle):
                raise ValueError("Invalid Team ID or bundle identifier")
            settings += ["application/export_project_only=true", f'application/app_store_team_id="{team}"',
                         f'application/bundle_identifier="{bundle}"', f'application/short_version="{version}"',
                         f'application/version="{build}"']
            destination = output / "Golf.ipa"  # Godot uses this stem for Golf.xcodeproj in project-only mode.
        (stage / "export_presets.cfg").write_text("\n".join(settings) + "\n", encoding="utf-8")
        run(godot, "--headless", "--path", stage, "--import")
        if target == "ios" and os.environ.get("GOLF_PACK_ONLY") == "1":
            run(godot, "--headless", "--path", stage, "--export-pack", name, output / "Golf.pck")
            return
        run(godot, "--headless", "--path", stage, "--export-release", name, destination)
        expected = destination if target == "windows" else output / "Golf.xcodeproj/project.pbxproj"
        if not expected.is_file() or not expected.stat().st_size:
            raise RuntimeError(f"Export did not produce {expected}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("install")
    sub.add_parser("version")
    task = sub.add_parser("export")
    task.add_argument("target", choices=["windows", "ios"])
    task.add_argument("output", type=Path)
    options = parser.parse_args()
    if options.command == "install":
        install()
    elif options.command == "version":
        print(checked_version())
    else:
        export(options.target, options.output)
