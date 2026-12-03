#!/usr/bin/env python3
"""Send command-line strings to grandMA3 onPC over OSC.

Usage:
    python3 tools/ma3cmd.py 'ReloadAllPlugins'
    python3 tools/ma3cmd.py 'ReloadAllPlugins' 'Plugin "WOT_RecipeReport"' \
        --wait WOT_recipe_report.csv

Each command goes as one OSC message: address /cmd, one string argument (type s),
UDP to 127.0.0.1:8000. onPC runs it as if typed on its command line.

SAFETY: only for the onPC copy of the show, never a live console. In onPC, turn
OSC "Receive Command" on only while you use this tool, and off afterwards
(see docs/workflow.md). The host is fixed to this Mac (loopback) on purpose.

Needs python-osc. If it is missing from the running Python, the script re-runs
itself with the repo's .venv (python3 -m venv .venv && .venv/bin/pip install python-osc).
"""
from __future__ import annotations

import argparse
import glob
import ipaddress
import os
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
VENV_PY = REPO / ".venv" / "bin" / "python"
LIBRARY = Path.home() / "MALightingTechnology" / "gma3_library"

try:
    from pythonosc.udp_client import SimpleUDPClient
except ImportError:
    # The venv python is a symlink to the base python, so compare prefixes, not paths.
    if VENV_PY.exists() and Path(sys.prefix).resolve() != (REPO / ".venv").resolve():
        os.execv(str(VENV_PY), [str(VENV_PY), *sys.argv])
    sys.exit("python-osc is missing. Run: python3 -m venv .venv && .venv/bin/pip install python-osc")


def loopback(host: str) -> bool:
    if host == "localhost":
        return True
    try:
        return ipaddress.ip_address(host).is_loopback
    except ValueError:
        return False


def wait_for(pattern: str, since: float, timeout: float) -> Path | None:
    """Wait for a file matching pattern newer than since. A relative pattern is looked up in the
    gma3 library and, if it names no folder, also in ma3-show-tools/ (where the plugins report)."""
    if os.path.isabs(pattern):
        fulls = [pattern]
    else:
        fulls = [str(LIBRARY / pattern)]
        if "/" not in pattern:
            fulls.append(str(LIBRARY / "ma3-show-tools" / pattern))
    end = time.time() + timeout
    while time.time() < end:
        hits = [Path(p) for full in fulls for p in glob.glob(full) if os.path.getmtime(p) >= since]
        if hits:
            newest = max(hits, key=lambda p: p.stat().st_mtime)
            time.sleep(0.5)  # let the plugin finish writing
            return newest
        time.sleep(0.5)
    return None


def main() -> int:
    ap = argparse.ArgumentParser(description="Send grandMA3 commands to onPC over OSC (/cmd).")
    ap.add_argument("commands", nargs="+", help="command strings, sent in order")
    ap.add_argument("--host", default="127.0.0.1", help="loopback only (default 127.0.0.1)")
    ap.add_argument("--port", type=int, default=8000, help="onPC OSC input port (default 8000)")
    ap.add_argument("--address", default="/cmd", help="OSC address (default /cmd)")
    ap.add_argument("--delay", type=float, default=0.5, help="seconds between commands (default 0.5)")
    ap.add_argument("--wait", metavar="GLOB",
                    help="after sending, wait for a new file matching GLOB (relative to gma3_library)")
    ap.add_argument("--timeout", type=float, default=120, help="seconds to wait for --wait (default 120)")
    ap.add_argument("--dry-run", action="store_true", help="print what would be sent, send nothing")
    args = ap.parse_args()

    if not loopback(args.host):
        print(f"Refusing host {args.host}: this tool only talks to onPC on this Mac.", file=sys.stderr)
        return 2

    client = SimpleUDPClient(args.host, args.port)
    started = time.time()
    for i, cmd in enumerate(args.commands):
        if i:
            time.sleep(args.delay)
        print(f"{'would send' if args.dry_run else 'sent'} {args.address} s {cmd!r} -> {args.host}:{args.port}")
        if not args.dry_run:
            client.send_message(args.address, cmd)

    if args.wait and not args.dry_run:
        found = wait_for(args.wait, started, args.timeout)
        if not found:
            print(f"No new file matching {args.wait} within {args.timeout:.0f} s.", file=sys.stderr)
            return 1
        print(f"new file: {found}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
