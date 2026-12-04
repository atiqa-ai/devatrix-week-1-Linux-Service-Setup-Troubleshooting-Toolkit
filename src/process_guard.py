#!/usr/bin/env python3
"""Linux-only process identity and race-safe termination for the Bash toolkit.

Exit codes: 0 success; 3 absent/stale/not yet ready; 1 unexpected/unsafe error.
A pidfd refers to a specific process, even if its numeric PID is later reused.
"""
import os
import select
import shutil
import signal
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PID_FILE = ROOT / "run" / "service.pid"
WEB_DIR = ROOT / "run" / "www"
HOST = "127.0.0.1"
BOOT_ID = Path("/proc/sys/kernel/random/boot_id")


class Stale(Exception):
    """Missing or no longer matching managed process."""


def prerequisites():
    if not hasattr(os, "pidfd_open") or not hasattr(signal, "pidfd_send_signal"):
        raise RuntimeError("Python with pidfd support (3.9+) is required")
    fd = os.pidfd_open(os.getpid())
    try:
        signal.pidfd_send_signal(fd, 0)
    finally:
        os.close(fd)


def inspect(pid, port):
    if pid <= 1 or not 1024 <= port <= 65535:
        raise ValueError("invalid PID or port")
    proc = Path(f"/proc/{pid}")
    try:
        if proc.stat().st_uid != os.getuid():
            raise Stale("process owner differs")
        # comm may contain spaces or parentheses; fields after the last ')' start at 3.
        fields = (proc / "stat").read_text().rsplit(")", 1)[1].split()
        if fields[0] in ("Z", "X"):
            raise Stale("process has exited")
        start_ticks = fields[19]  # /proc/PID/stat field 22
        argv = (proc / "cmdline").read_bytes().rstrip(b"\0").split(b"\0")
        expected = ["-u", "-m", "http.server", str(port), "--bind", HOST,
                    "--directory", str(WEB_DIR)]
        if [os.fsdecode(arg) for arg in argv[1:]] != expected:
            raise Stale("process command line differs")
        executable = shutil.which("python3")
        if not executable or not os.path.samefile(proc / "exe", executable):
            raise Stale("process executable differs")
        return start_ticks, BOOT_ID.read_text().strip()
    except (FileNotFoundError, ProcessLookupError):
        raise Stale("process no longer exists") from None


def read_record():
    try:
        lines = PID_FILE.read_text().splitlines()
    except FileNotFoundError:
        raise Stale("PID record missing") from None
    if len(lines) != 4 or not lines[0].isdigit() or not lines[1].isdigit() or not lines[3].isdigit():
        raise ValueError("malformed PID record; inspect manually")
    pid, ticks, boot, port = int(lines[0]), lines[1], lines[2], int(lines[3])
    if pid <= 1 or not 1024 <= port <= 65535:
        raise ValueError("invalid PID record; inspect manually")
    return pid, ticks, boot, port


def verify(record):
    pid, ticks, boot, port = record
    if (ticks, boot) != inspect(pid, port):
        raise Stale("process start time or boot ID differs")


def record(pid, port):
    ticks, boot = inspect(pid, port)
    tmp = PID_FILE.with_suffix(".tmp")
    tmp.write_text(f"{pid}\n{ticks}\n{boot}\n{port}\n")
    os.chmod(tmp, 0o600)
    tmp.replace(PID_FILE)


def stop():
    try:
        identity = read_record()
        pid = identity[0]
        # Open before verification; signalling this descriptor cannot target a reused PID.
        try:
            fd = os.pidfd_open(pid)
        except ProcessLookupError:
            raise Stale("process already exited") from None
        try:
            verify(identity)
            try:
                signal.pidfd_send_signal(fd, signal.SIGTERM)
            except ProcessLookupError:
                pass
            poller = select.poll()
            poller.register(fd, select.POLLIN)
            if not poller.poll(5000):
                raise RuntimeError("SIGTERM timeout; no forced kill attempted")
        finally:
            os.close(fd)
    except Stale:
        PID_FILE.unlink(missing_ok=True)
        raise
    PID_FILE.unlink(missing_ok=True)


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        if action == "prerequisites":
            prerequisites()
        elif action == "record" and len(sys.argv) == 4:
            record(int(sys.argv[2]), int(sys.argv[3]))
        elif action == "check":
            identity = read_record()
            verify(identity)
            print(identity[0], identity[3])
        elif action == "stop":
            stop()
        else:
            raise ValueError("expected prerequisites, record PID PORT, check or stop")
        return 0
    except Stale as exc:
        if action != "record":
            print(f"Process status: {exc}", file=sys.stderr)
        return 3
    except (OSError, ValueError, RuntimeError, IndexError) as exc:
        print(f"Process guard error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
