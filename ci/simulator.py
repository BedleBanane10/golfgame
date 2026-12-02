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
    with tempfile.TemporaryDirectory() as tmp:
        stdout, stderr = (Path(tmp) / name for name in ('app.out', 'app.err'))
        command('xcrun', 'simctl', 'launch', f'--stdout={stdout}', f'--stderr={stderr}',
                udid, bundle)
        for _ in range(60):
            log = '\n'.join(path.read_text(errors='replace') for path in (stdout, stderr) if path.exists())
            if 'GOLF_PROBE_READY' in log:
                break
            time.sleep(1)
        else:
            raise RuntimeError('Simulator did not reach main scene. Output: ' + log[-3000:])
    command('xcrun', 'simctl', 'io', udid, 'screenshot', output / 'simulator.png')
    command('ditto', '-c', '-k', '--keepParent', app, output / 'Golf-simulator.zip')
    (output / 'evidence.txt').write_text(device['name'] + '\n' + log, encoding='utf-8')

if __name__ == '__main__':
    main()
