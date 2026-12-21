"""IMDSv2-only EC2 identity lookup."""

import logging
import urllib.error
import urllib.request

logger = logging.getLogger(__name__)
_BASE_URL = "http://169.254.169.254/latest"


def get_instance_metadata(timeout=1):
    """Fetch selected non-secret instance fields using an IMDSv2 token."""
    try:
        token_request = urllib.request.Request(
            f"{_BASE_URL}/api/token", data=b"", method="PUT",
            headers={"X-aws-ec2-metadata-token-ttl-seconds": "60"},
        )
        with urllib.request.urlopen(token_request, timeout=timeout) as response:
            token = response.read().decode("utf-8")
        headers = {"X-aws-ec2-metadata-token": token}

        def fetch(path):
            request = urllib.request.Request(f"{_BASE_URL}/meta-data/{path}", headers=headers)
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return response.read().decode("utf-8")

        return {
            "status": "available",
            "instance_id": fetch("instance-id"),
            "availability_zone": fetch("placement/availability-zone"),
            "private_ip": fetch("local-ipv4"),
            "instance_type": fetch("instance-type"),
        }
    except (OSError, urllib.error.URLError, UnicodeError, TimeoutError):
        logger.info("EC2 metadata is unavailable")
        return {"status": "unavailable", "instance_id": None,
                "availability_zone": None, "private_ip": None, "instance_type": None}
