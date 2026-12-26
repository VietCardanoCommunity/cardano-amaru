"""Spawn and manage amaru.exe subprocesses, streaming parsed output events into a queue."""
import os
import queue
import signal
import subprocess
import threading

from core import log_parser

CREATE_NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)
CREATE_NEW_PROCESS_GROUP = getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0)


class AmaruProcess:
    """One running (or finished) amaru subprocess.

    Output lines are parsed into events and pushed to `events` queue as they arrive.
    A final event {"kind": "process_exit", "returncode": int} marks the end.
    """

    def __init__(self, exe_path, args, cwd, extra_env=None):
        self.exe_path = exe_path
        self.args = args
        self.cwd = cwd
        self.extra_env = extra_env or {}
        self.events = queue.Queue()
        self.proc = None
        self._threads = []

    @property
    def running(self):
        return self.proc is not None and self.proc.poll() is None

    def start(self):
        env = dict(os.environ)
        env.update(self.extra_env)
        # force plain output without ANSI colors so text parsing stays clean
        env.setdefault("AMARU_COLOR", "never")
        env.setdefault("NO_COLOR", "1")
        cmd = [self.exe_path] + self.args
        self.proc = subprocess.Popen(
            cmd,
            cwd=self.cwd,
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            stdin=subprocess.DEVNULL,
            text=True,
            encoding="utf-8",
            errors="replace",
            bufsize=1,
            creationflags=CREATE_NO_WINDOW | CREATE_NEW_PROCESS_GROUP,
        )
        t = threading.Thread(target=self._reader, daemon=True)
        t.start()
        self._threads.append(t)
        return self

    def _reader(self):
        try:
            for line in self.proc.stdout:
                event = log_parser.parse_line(line)
                if event:
                    self.events.put(event)
        except (OSError, ValueError):
            pass
        finally:
            rc = self.proc.wait()
            self.events.put({"kind": "process_exit", "returncode": rc})

    def stop(self, timeout=8):
        """Try graceful Ctrl-Break, then terminate, then kill."""
        if not self.running:
            return
        try:
            self.proc.send_signal(signal.CTRL_BREAK_EVENT)
        except (OSError, AttributeError, ValueError):
            pass
        try:
            self.proc.wait(timeout=timeout)
            return
        except subprocess.TimeoutExpired:
            pass
        try:
            self.proc.terminate()
            self.proc.wait(timeout=5)
        except (subprocess.TimeoutExpired, OSError):
            try:
                self.proc.kill()
            except OSError:
                pass
