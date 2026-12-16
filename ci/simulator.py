"""Build, launch and capture the project-only iOS export on the runner simulator."""
import json
from pathlib import Path
import subprocess
import tempfile
import time

from simulator_update import OLD_MARKER, build_app, install_over_fixture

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
    app = build_app(Path('build/xcode/Golf.xcodeproj'), Path('build/products'))
    marker, original, current = install_over_fixture(udid, app)
    bundle = 'org.golfroguelite.probe'
    command('xcrun', 'simctl', 'launch', udid, bundle)
    # The iOS release player may route prints away from stdout. Verify the HUD itself.
    receipt = marker.with_name('menu-update.txt')
    expected = current.replace(' · ', ' · Build ') + ' · Marke ' + OLD_MARKER
    with tempfile.TemporaryDirectory() as tmp:
        reader = Path(tmp) / 'read-hud'
        command('xcrun', 'swiftc', 'ci/read_hud.swift', '-o', reader)
        for _ in range(12):
            command('xcrun', 'simctl', 'io', udid, 'screenshot', output / 'simulator.png')
            result = command(reader, output / 'simulator.png', capture_output=True, text=True)
            log = result.stdout.strip()
            menu = receipt.read_text() if receipt.exists() else ''
            if (any(label in log.casefold() for label in ('neuer run', 'neue hafenrunde')) and 'Hafengrün' in menu
                    and expected in menu):
                log += '\n' + menu
                break
            time.sleep(3)
        else:
            raise RuntimeError('Main HUD not visible in simulator screenshot. Recognized: ' + log + ' Menu: ' + menu)
    if marker.read_bytes() != original:
        raise RuntimeError('The running app changed the saved marker')
    log += f'\nUpdated {OLD_MARKER} to {current} without uninstall. Original marker verified.\n'
    command('ditto', '-c', '-k', '--keepParent', app, output / 'Golf-simulator.zip')
    (output / 'evidence.txt').write_text(device['name'] + '\n' + log, encoding='utf-8')

if __name__ == '__main__':
    main()
