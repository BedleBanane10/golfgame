"""Bound long, noninteractive command output; retain raw local logs."""
import argparse
import collections
import os
import subprocess
import sys
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--head", type=int, default=20)
    parser.add_argument("--tail", type=int, default=60)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    cmd = args.command
    if cmd and cmd[0] == "--":
        cmd = cmd[1:]
    if not cmd or args.head < 0 or args.tail < 0:
        parser.error("provide a command and nonnegative bounds")
    with tempfile.NamedTemporaryFile(prefix="agent-log-", suffix=".log", delete=False) as log:
        path = log.name
        try:
            rc = subprocess.call(cmd, stdout=log, stderr=subprocess.STDOUT)
        except OSError as exc:
            print(f"Cannot start command: {exc}", file=sys.stderr)
            os.unlink(path)
            return 127
    first = []
    last = collections.deque(maxlen=args.tail)
    count = 0
    with open(path, encoding="utf-8", errors="replace") as log:
        for line in log:
            count += 1
            # Limit individual displayed lines, not the preserved raw file.
            line = line.rstrip("\r\n")
            if len(line) > 1000:
                line = line[:500] + " ... " + line[-500:]
            if count <= args.head:
                first.append(line)
            else:
                last.append(line)
    for line in first:
        print(line)
    omitted = count - len(first) - len(last)
    if omitted:
        print(f"... {omitted} lines omitted ...")
    for line in last:
        print(line)
    print(f"Exit: {rc}; raw log: {path}; lines: {count}")
    return rc if rc >= 0 else 128 - rc


if __name__ == "__main__":
    sys.exit(main())
