"""Process resource monitor using psutil: RSS, CPU, disk IO rates of the amaru child process."""
import os
import threading
import time

import psutil


class ProcessMonitor:
    """Poll a subprocess pid for resource usage. Call poll() periodically (e.g. every 2s)."""

    def __init__(self):
        self._proc = None
        self._last_io = None
        self._last_time = None
        self._lock = threading.Lock()

    def attach(self, pid):
        with self._lock:
            try:
                self._proc = psutil.Process(pid)
                self._proc.cpu_percent(None)  # prime the cpu measurement
            except psutil.Error:
                self._proc = None
            self._last_io = None
            self._last_time = None

    def detach(self):
        with self._lock:
            self._proc = None

    def poll(self):
        """Return dict with rss_mb, cpu_pct, read_kbs, write_kbs, threads or None if unavailable."""
        with self._lock:
            proc = self._proc
        if proc is None:
            return None
        try:
            if not proc.is_running():
                return None
            mem = proc.memory_info()
            cpu = proc.cpu_percent(None)
            threads = proc.num_threads()
            read_kbs = write_kbs = 0.0
            now = time.time()
            try:
                io = proc.io_counters()
                if self._last_io is not None and self._last_time is not None:
                    dt = now - self._last_time
                    if dt > 0:
                        read_kbs = max(0, (io.read_bytes - self._last_io.read_bytes)) / dt / 1024
                        write_kbs = max(0, (io.write_bytes - self._last_io.write_bytes)) / dt / 1024
                self._last_io = io
                self._last_time = now
            except (psutil.Error, AttributeError):
                pass
            return {
                "rss_mb": mem.rss / (1024 * 1024),
                "cpu_pct": cpu,
                "read_kbs": read_kbs,
                "write_kbs": write_kbs,
                "threads": threads,
            }
        except psutil.Error:
            return None


def dir_size_bytes(path, stop_event=None):
    """Total size of a directory tree in bytes; safe on missing dirs."""
    total = 0
    try:
        for root, _dirs, files in os.walk(path):
            if stop_event is not None and stop_event.is_set():
                return total
            for name in files:
                try:
                    total += os.path.getsize(os.path.join(root, name))
                except OSError:
                    pass
    except OSError:
        pass
    return total


class DbSizeTracker:
    """Compute chain/ledger db sizes in a background thread, refresh on demand."""

    def __init__(self):
        self.sizes = {}
        self._thread = None
        self._stop = threading.Event()

    def refresh(self, data_dir, network):
        if self._thread and self._thread.is_alive():
            return  # previous scan still running
        self._stop.set()
        self._stop = threading.Event()
        stop = self._stop

        def work():
            result = {}
            for kind in ("chain", "ledger"):
                result[kind] = dir_size_bytes(os.path.join(data_dir, f"{kind}.{network}.db"), stop)
            result["snapshots"] = dir_size_bytes(os.path.join(data_dir, "snapshots"), stop)
            if not stop.is_set():
                self.sizes = result

        self._thread = threading.Thread(target=work, daemon=True)
        self._thread.start()
