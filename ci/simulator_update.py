"""Exercise a real Simulator install over a test-only predecessor without uninstalling."""
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
OLD_VERSION = '0.0.0'
OLD_BUILD = '1'
OLD_MARKER = f'{OLD_VERSION} · {OLD_BUILD}'
BUNDLE = 'org.golfroguelite.probe'


def run(*args, **kwargs):
    return subprocess.run([str(arg) for arg in args], check=True, **kwargs)


def build_app(project, products):
    run('xcodebuild', '-project', project, '-scheme', 'Golf',
        '-configuration', 'Release', '-destination', 'generic/platform=iOS Simulator',
        '-sdk', 'iphonesimulator', 'ARCHS=x86_64', 'ONLY_ACTIVE_ARCH=NO', 'EXCLUDED_ARCHS=',
        '-derivedDataPath', products, 'SUPPORTED_PLATFORMS=iphonesimulator',
        'CODE_SIGNING_ALLOWED=NO', 'build')
    app, = (products / 'Build/Products/Release-iphonesimulator').glob('*.app')
    return app


def prepare_fixture(source):
    # The bootstrap exists only in the private staging directory on the runner.
    # It presses the actual marker button, exercising the same save handler as a tap.
    shutil.copytree(ROOT / 'app', source / 'app')
    for name in ('assets', 'locales', 'content'):
        if (ROOT / name).is_dir():
            shutil.copytree(ROOT / name, source / name)
    (source / 'ci').mkdir()
    shutil.copyfile(ROOT / 'ci/godot.py', source / 'ci/godot.py')
    config = (ROOT / 'project.godot').read_text()
    config, count = re.subn(r'^config/version="[^"]+"$', f'config/version="{OLD_VERSION}"',
                            config, flags=re.MULTILINE)
    if count != 1:
        raise ValueError('Expected one application version')
    config = config.replace("res://app/harbor.tscn", "res://app/main.tscn")
    (source / 'project.godot').write_text(config)
    (source / 'app/fixture.gd').write_text(
        'extends "res://app/main.gd"\n\n'
        'func _ready() -> void:\n'
        '\tsuper._ready()\n'
        '\tmarker_button.pressed.emit()\n')
    scene = source / 'app/main.tscn'
    text = scene.read_text()
    if text.count('res://app/main.gd') != 1:
        raise ValueError('Update the fixture for the new main scene')
    scene.write_text(text.replace('res://app/main.gd', 'res://app/fixture.gd'))


def data_dir(udid):
    answer = run('xcrun', 'simctl', 'get_app_container', udid, BUNDLE, 'data',
                 capture_output=True, text=True)
    return Path(answer.stdout.strip())


def current_info(app):
    info = plistlib.loads((app / 'Info.plist').read_bytes())
    if info['CFBundleIdentifier'] != BUNDLE:
        raise ValueError('Unexpected bundle identifier')
    return info['CFBundleShortVersionString'], str(info['CFBundleVersion'])


def install_over_fixture(udid, current):
    version, number = current_info(current)
    if tuple(map(int, version.split('.'))) <= (0, 0, 0):
        raise ValueError('Release version must be newer than the fixture')
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        source = work / 'old-project'
        prepare_fixture(source)
        run(sys.executable, source / 'ci/godot.py', 'export', 'ios', work / 'xcode',
            env={**os.environ, 'GOLF_BUILD': OLD_BUILD})
        previous = build_app(work / 'xcode/Golf.xcodeproj', work / 'products')
        if current_info(previous) != (OLD_VERSION, OLD_BUILD):
            raise ValueError('Unexpected predecessor version')
        run('xcrun', 'simctl', 'install', udid, previous)
        container = data_dir(udid)
        if list(container.rglob('install_marker.cfg')):
            raise RuntimeError('Expected pristine fixture install')
        run('xcrun', 'simctl', 'launch', udid, BUNDLE)
        for _ in range(90):
            matches = list(container.rglob('install_marker.cfg'))
            if len(matches) == 1 and OLD_MARKER in matches[0].read_text():
                break
            time.sleep(1)
        else:
            raise RuntimeError('The fixture did not save the original version')
        relative = matches[0].relative_to(container)
        original = matches[0].read_bytes()
        run('xcrun', 'simctl', 'terminate', udid, BUNDLE)
        run('xcrun', 'simctl', 'install', udid, current)
        new_container = data_dir(udid)
        marker = new_container / relative
        if marker.read_bytes() != original:
            raise RuntimeError('Installing the new version changed the saved marker')
        installed = run('xcrun', 'simctl', 'get_app_container', udid, BUNDLE, 'app',
                        capture_output=True, text=True).stdout.strip()
        if current_info(Path(installed)) != (version, number):
            raise RuntimeError('Updated version was not installed')
    return marker, original, f'{version} · {number}'
