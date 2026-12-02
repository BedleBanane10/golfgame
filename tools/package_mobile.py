"""Build a small source project that can be opened by a mobile Godot editor."""
import argparse
import os
import re
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]


def package_project(destination):
    files = [ROOT / 'project.godot']
    for directory in ('app', 'content', 'assets', 'locales'):
        base = ROOT / directory
        if base.exists():
            files.extend(p for p in sorted(base.rglob('*')) if p.is_file()
                         and not p.is_symlink() and p.suffix != '.import' and not any(part.startswith('.') for part in p.relative_to(base).parts))
    destination.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(destination, 'w', ZIP_DEFLATED) as archive:
        for source in files:
            relative = 'HarborLinks/' + source.relative_to(ROOT).as_posix()
            if source.name == 'project.godot' and 'GITHUB_RUN_NUMBER' in os.environ:
                number = os.environ['GITHUB_RUN_NUMBER']
                if not re.fullmatch(r'[1-9][0-9]*', number):
                    raise ValueError('Invalid CI build number')
                config, count = re.subn(r'^config/build_number="[^"]*"$',
                                        f'config/build_number="{number}"',
                                        source.read_text(), flags=re.MULTILINE)
                if count != 1:
                    raise ValueError('Missing or ambiguous build number')
                archive.writestr(relative, config)
            else:
                archive.write(source, relative)
    with ZipFile(destination) as archive:
        if archive.testzip() or 'HarborLinks/app/main.tscn' not in archive.namelist():
            raise ValueError('Invalid project archive')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('destination', type=Path)
    package_project(parser.parse_args().destination)
