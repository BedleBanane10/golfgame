"""Build, launch and capture the project-only iOS export on the runner simulator."""
import json
from pathlib import Path
import subprocess
import tempfile
import time

def command(*args, **kwargs):
    return subprocess.run([str(arg) for arg in args], check=True, **kwargs)

def main():
    output = Path('dist').resolve()
    output.mkdir(exist_ok=True)
    listing = command('xcrun', 'simctl', 'list', 'devices', 'available', '-j',
                      capture_output=True, text=True)
    runtimes = json.loads(listing.stdout)['devices']
    candidates = [device for runtime, devices in reversed(sorted(runtimes.items()))
                  if '.iOS-' in runtime for device in devices if device['name'].startswith('iPhone')]
    device = next((d for d in candidates if d['name'] == 'iPhone 16'), None)
    if not candidates:
        raise RuntimeError('Runner has no iPhone simulator')
    device = device or candidates[0]
    udid = device['udid']
    print('Simulator', device['name'], udid, flush=True)
    if device['state'] != 'Booted':
        command('xcrun', 'simctl', 'boot', udid)
    command('xcrun', 'simctl', 'bootstatus', udid, '-b')
    command('xcodebuild', '-project', 'build/xcode/Golf.xcodeproj', '-scheme', 'Golf',
            '-configuration', 'Release', '-destination', 'generic/platform=iOS Simulator', '-sdk', 'iphonesimulator',
            'ARCHS=x86_64', 'ONLY_ACTIVE_ARCH=NO', 'EXCLUDED_ARCHS=',
            '-derivedDataPath', 'build/products', 'SUPPORTED_PLATFORMS=iphonesimulator',
            'CODE_SIGNING_ALLOWED=NO', 'build')
    app, = Path('build/products/Build/Products/Release-iphonesimulator').glob('*.app')
    command('xcrun', 'simctl', 'install', udid, app)
    bundle = 'org.golfroguelite.probe'
    command('xcrun', 'simctl', 'launch', udid, bundle)
    # The iOS release player may route prints away from stdout. Verify the HUD itself.
    with tempfile.TemporaryDirectory() as tmp:
        reader = Path(tmp) / 'read-hud'
        command('xcrun', 'swiftc', 'ci/read_hud.swift', '-o', reader)
        for _ in range(12):
            command('xcrun', 'simctl', 'io', udid, 'screenshot', output / 'simulator.png')
            result = command(reader, output / 'simulator.png', capture_output=True, text=True)
            log = result.stdout.strip()
            if 'hafengrün' in log.casefold() and 'abschlagen' in log.casefold():
                break
            time.sleep(3)
        else:
            raise RuntimeError('Main HUD not visible in simulator screenshot. Recognized: ' + log)
    command('ditto', '-c', '-k', '--keepParent', app, output / 'Golf-simulator.zip')
    (output / 'evidence.txt').write_text(device['name'] + '\n' + log, encoding='utf-8')

if __name__ == '__main__':
    main()
