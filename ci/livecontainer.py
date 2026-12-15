"""Package a data-only Godot update using Hafengrün's verified unsigned iOS runtime."""
import argparse
import hashlib
import os
from pathlib import Path
import plistlib
import struct
import subprocess
import tempfile
from zipfile import ZipFile

from godot import ROOT, VERSION, checked_version, export, project_build

BASE = "Hafengruen-0.10.0-Build-42-LiveContainer.ipa"
URL = f"https://github.com/BedleBanane10/golfgame/releases/download/v0.10.0-build.42/{BASE}"
SHA256 = "f4bbd28e4aa985a02a1fa453ec7e4e03c91cc903fc301c3edf5f6e842a08029b"
APP = "Payload/Golf.app/"


def verify(ipa, pack, version, build):
    with ZipFile(ipa) as archive:
        info = plistlib.loads(archive.read(APP + "Info.plist"))
        entry = archive.getinfo(APP + "Golf")
        binary = archive.read(entry)
        if (archive.testzip() or archive.read(APP + "Golf.pck") != pack
                or info["CFBundleSupportedPlatforms"] != ["iPhoneOS"]
                or info["CFBundleIdentifier"] != "org.golfroguelite.probe"
                or info["CFBundleExecutable"] != "Golf"
                or info["CFBundleVersion"] != build
                or info["CFBundleShortVersionString"] != version
                or not entry.external_attr >> 16 & 0o111
                or any("_CodeSignature" in n or n.endswith(".mobileprovision")
                       for n in archive.namelist())):
            raise ValueError("Invalid IPA contents")
        if struct.unpack_from("<II", binary) != (0xFEEDFACF, 0x0100000C):
            raise ValueError("Expected arm64 Mach-O")
        offset = 32
        ios = False
        for _ in range(struct.unpack_from("<I", binary, 16)[0]):
            cmd, length = struct.unpack_from("<II", binary, offset)
            if cmd == 0x32:  # LC_BUILD_VERSION, PLATFORM_IOS
                ios = struct.unpack_from("<I", binary, offset + 8)[0] == 2
            offset += length
        if not ios:
            raise ValueError("Expected iOS device runtime")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", required=True)
    parser.add_argument("--base", type=Path, default=ROOT / "dist" / "runtime" / BASE)
    args = parser.parse_args()
    version = checked_version()
    if args.build != project_build():
        raise ValueError("Build must match project.godot")
    if VERSION != "4.7.2" or not subprocess.check_output(
            [os.environ.get("GODOT", "godot"), "--version"], text=True).startswith("4.7.2.stable.official.ed1daf0bf"):
        raise ValueError("Runtime change requires a fresh Xcode build")
    output = ROOT / "dist"
    output.mkdir(exist_ok=True)
    ipa = output / f"Hafengruen-{version}-Build-{args.build}-LiveContainer.ipa"
    with tempfile.TemporaryDirectory(dir=output) as folder:
        temp = Path(folder)
        if not args.base.exists() and args.base == output / "runtime" / BASE:
            args.base.parent.mkdir(exist_ok=True)
            subprocess.run(["curl", "-fsSL", URL, "-o", temp / BASE], check=True)
            if hashlib.sha256((temp / BASE).read_bytes()).hexdigest() != SHA256:
                raise ValueError("Unexpected downloaded runtime")
            (temp / BASE).replace(args.base)
        if hashlib.sha256(args.base.read_bytes()).hexdigest() != SHA256:
            raise ValueError("Expected the published Build 42 IPA")
        os.environ["GOLF_BUILD"] = args.build
        export("ios", temp / "ios")
        pck = temp / "ios/Golf.pck"
        pack = pck.read_bytes()
        with ZipFile(args.base) as source, ZipFile(temp / ipa.name, "w") as target:
            for entry in source.infolist():
                data = source.read(entry)
                if entry.filename == APP + "Info.plist":
                    info = plistlib.loads(data)
                    info.update(CFBundleShortVersionString=version, CFBundleVersion=args.build)
                    data = plistlib.dumps(info, fmt=plistlib.FMT_BINARY)
                elif entry.filename == APP + "Golf.pck":
                    data = pack
                target.writestr(entry, data)
        verify(temp / ipa.name, pack, version, args.build)
        result = subprocess.run([os.environ.get("GODOT", "godot"), "--headless", "--main-pack", pck,
                                 "--quit-after", "5"], cwd=temp, check=True, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if f"GOLF_PROBE_READY {version} · Build {args.build}" not in result.stdout.splitlines() or "ERROR:" in result.stdout:
            raise ValueError(result.stdout)
        (temp / ipa.name).replace(ipa)
    print(hashlib.sha256(ipa.read_bytes()).hexdigest(), ipa)


if __name__ == "__main__":
    main()
