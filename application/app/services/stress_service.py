"""Single-run bounded CPU stress manager."""

import fcntl
import os
import stat
import threading
import time


class StressManager:
    def __init__(self):
        self._lock = threading.Lock()
        self._running = False
        self._last_result = None
        self._lock_file = None

    def start(self, duration, workers):
        with self._lock:
            if self._running:
                return {"status": "already_running"}
            # The advisory lock is shared by Gunicorn worker processes on this host.
            lock_fd = os.open("/tmp/aws-cloud-operations-stress.lock",
                              os.O_CREAT | os.O_RDWR | getattr(os, "O_NOFOLLOW", 0), 0o600)
            lock_info = os.fstat(lock_fd)
            if not stat.S_ISREG(lock_info.st_mode) or lock_info.st_uid != os.geteuid():
                os.close(lock_fd)
                return {"status": "unavailable"}
            try:
                fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                os.close(lock_fd)
                return {"status": "already_running"}
            self._running = True
            self._lock_file = lock_fd
        return self._run(duration, workers)

    def _run(self, duration, workers):
        started = time.monotonic()
        stop_event = threading.Event()

        def consume_cpu():
            value = 1
            while not stop_event.is_set():
                value = (value * 3 + 1) % 1000003

        threads = [threading.Thread(target=consume_cpu, daemon=True) for _ in range(workers)]
        started_threads = []
        try:
            for worker in threads:
                worker.start()
                started_threads.append(worker)
            stop_event.wait(duration)
        finally:
            stop_event.set()
            for worker in started_threads:
                worker.join(timeout=1)
            with self._lock:
                self._running = False
                self._last_result = {
                    "status": "completed",
                    "execution_duration_seconds": round(time.monotonic() - started, 2),
                    "workers": workers,
                }
                if self._lock_file is not None:
                    fcntl.flock(self._lock_file, fcntl.LOCK_UN)
                    os.close(self._lock_file)
                    self._lock_file = None

    def status(self):
        with self._lock:
            return {"status": "running" if self._running else "idle",
                    "last_result": self._last_result}


stress_manager = StressManager()
