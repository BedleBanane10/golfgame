"""Build and verify a device-only, unsigned test package from the Godot export."""
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile
import zipfile

from godot import checked_version


def command(*args):
    return subprocess.run(args, check=True, text=True, stdout=subprocess.PIPE).stdout


def main():
    version = checked_version()
    build = os.environ["GITHUB_RUN_NUMBER"]
    output = Path("dist-device").resolve()
    output.mkdir(exist_ok=True)
    ipa = output / f"Hafengruen-{version}-Build-{build}-LiveContainer.ipa"
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        products = work / "products"
        subprocess.run([
            "xcodebuild", "-project", "build/xcode/Golf.xcodeproj", "-scheme", "Golf",
            "-configuration", "Release", "-sdk", "iphoneos",
            "-destination", "generic/platform=iOS", "-derivedDataPath", products,
            "ARCHS=arm64", "ONLY_ACTIVE_ARCH=NO", "SUPPORTED_PLATFORMS=iphoneos",
            "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO", "build"
        ], check=True)
        app, = (products / "Build/Products/Release-iphoneos").glob("*.app")
        info = plistlib.loads((app / "Info.plist").read_bytes())
        exe = app / info["CFBundleExecutable"]
        if (info.get("CFBundleSupportedPlatforms") != ["iPhoneOS"]
                or info["CFBundleShortVersionString"] != version
                or str(info["CFBundleVersion"]) != build
                or info["CFBundleIdentifier"] != "org.golfroguelite.probe"
                or not any(app.rglob("*.pck"))):
            raise ValueError("Device platform, build metadata or game content mismatch")
        if command("xcrun", "lipo", "-archs", exe).strip() != "arm64":
            raise ValueError("Expected arm64 device executable")
        if not any(line.split() == ["platform", "IOS"] for line in
                   command("xcrun", "vtool", "-show-build", exe).splitlines()):
            raise ValueError("Executable was not compiled for iOS devices")
        if (app / "embedded.mobileprovision").exists() or (app / "_CodeSignature").exists():
            raise ValueError("Unexpected signing assets in the test app")
        payload = work / "Payload"
        payload.mkdir()
        shutil.copytree(app, payload / app.name, symlinks=True)
        command("ditto", "-c", "-k", "--norsrc", "--keepParent", payload, ipa)
        with zipfile.ZipFile(ipa) as archive:
            entry = archive.getinfo(f"Payload/{app.name}/{exe.name}")
            if not entry.file_size or not entry.external_attr >> 16 & 0o111 or archive.testzip():
                raise ValueError("IPA failed integrity or executable permission check")
    print(f"Verified iPhoneOS arm64 package {ipa.name}")


if __name__ == "__main__":
    main()
