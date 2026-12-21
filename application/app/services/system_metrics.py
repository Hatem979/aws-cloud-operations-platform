"""Local EC2 host metrics collected with psutil."""

import logging

import psutil

logger = logging.getLogger(__name__)


def get_system_metrics():
    try:
        memory = psutil.virtual_memory()
        disk = psutil.disk_usage("/")
        return {
            "status": "available",
            "cpu_percent": psutil.cpu_percent(interval=0.1),
            "memory_percent": memory.percent,
            "memory_available_bytes": memory.available,
            "disk_percent": disk.percent,
            "disk_free_bytes": disk.free,
        }
    except (OSError, RuntimeError, psutil.Error):
        logger.warning("Unable to collect local system metrics")
        return {"status": "unavailable"}
