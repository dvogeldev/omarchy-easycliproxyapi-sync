#!/usr/bin/env python3
"""Watch Omarchy's wallpaper link and keep the generated theme asset current."""

from __future__ import annotations

import fcntl
from pathlib import Path
import subprocess
import sys
import time

HOME = Path.home()
CURRENT = HOME / ".local/state/omarchy/current"
BACKGROUND = CURRENT / "background"
LOCK = Path("/tmp/easycliproxyapi-omarchy-watch.lock")
SYNC = HOME / ".config/omarchy/lib/easycliproxyapi-omarchy-sync.py"


def sync() -> None:
    subprocess.run(
        [sys.executable, str(SYNC)],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
        timeout=30,
    )


def main() -> int:
    with LOCK.open("w") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return 0
        sync()
        last = BACKGROUND.readlink() if BACKGROUND.is_symlink() else None
        while True:
            result = subprocess.run(
                ["inotifywait", "-q", "-e", "create,moved_to,delete", str(CURRENT)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                check=False,
            )
            if result.returncode != 0:
                time.sleep(5)
                continue
            time.sleep(.5)
            current = BACKGROUND.readlink() if BACKGROUND.is_symlink() else None
            if current != last:
                last = current
                sync()


if __name__ == "__main__":
    raise SystemExit(main())
