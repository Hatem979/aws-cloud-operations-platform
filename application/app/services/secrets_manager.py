"""Secrets Manager access with a small in-memory TTL cache."""

import json
import logging
import threading
import time

import boto3
from botocore.exceptions import BotoCoreError, ClientError
from botocore.config import Config as BotoConfig

logger = logging.getLogger(__name__)
_cache_lock = threading.Lock()
_cached_secret = None
_cache_expiry = 0.0
_cached_identifier = None


class SecretRetrievalError(RuntimeError):
    """Raised when credentials cannot be loaded safely."""


def get_database_secret(config):
    """Return parsed credentials without logging secret values."""
    global _cache_expiry, _cached_identifier, _cached_secret
    identifier = config.get("DB_SECRET_ARN", "")
    if not identifier:
        raise SecretRetrievalError("DB_SECRET_ARN is not configured")
    ttl = max(0, int(config.get("SECRET_CACHE_TTL", 300)))
    now = time.monotonic()
    with _cache_lock:
        if _cached_identifier == identifier and _cached_secret and now < _cache_expiry:
            return dict(_cached_secret)
        try:
            timeout = config.get("AWS_API_TIMEOUT", 3)
            client = boto3.client(
                "secretsmanager",
                region_name=config["AWS_REGION"],
                config=BotoConfig(
                    connect_timeout=timeout,
                    read_timeout=timeout,
                    retries={"max_attempts": 2, "mode": "standard"},
                ),
            )
            response = client.get_secret_value(SecretId=identifier)
            secret = json.loads(response["SecretString"])
            required = ("username", "password", "host", "port", "database")
            if not all(key in secret for key in required):
                raise ValueError("secret is missing required fields")
            secret["port"] = int(secret["port"])
        except (ClientError, BotoCoreError) as error:
            logger.warning("Unable to retrieve database secret (%s)",
                           getattr(error, "response", {}).get("Error", {}).get("Code", "AWS error"))
            raise SecretRetrievalError("Database credentials are unavailable") from None
        except (KeyError, ValueError, TypeError, json.JSONDecodeError):
            logger.warning("Database secret has an invalid format")
            raise SecretRetrievalError("Database credentials are unavailable") from None
        _cached_identifier = identifier
        _cached_secret = secret
        _cache_expiry = now + ttl
        return dict(secret)
