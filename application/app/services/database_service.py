"""Minimal read-only RDS connectivity check."""

import logging
import time

import pymysql
from pymysql.err import MySQLError

from app.services.secrets_manager import SecretRetrievalError, get_database_secret

logger = logging.getLogger(__name__)


def check_database(config):
    started = time.perf_counter()
    connection = None
    try:
        credentials = get_database_secret(config)
        connection = pymysql.connect(
            host=credentials["host"], port=credentials["port"],
            user=credentials["username"], password=credentials["password"],
            database=credentials["database"], connect_timeout=config["DB_CONNECT_TIMEOUT"],
            read_timeout=config["DB_CONNECT_TIMEOUT"], write_timeout=config["DB_CONNECT_TIMEOUT"],
            cursorclass=pymysql.cursors.DictCursor,
        )
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            cursor.fetchone()
        elapsed_ms = round((time.perf_counter() - started) * 1000, 2)
        return {"status": "connected", "response_time_ms": elapsed_ms}
    except (SecretRetrievalError, MySQLError, OSError, TimeoutError):
        logger.warning("Database health check failed")
        elapsed_ms = round((time.perf_counter() - started) * 1000, 2)
        return {"status": "unavailable", "response_time_ms": elapsed_ms}
    finally:
        if connection is not None:
            try:
                connection.close()
            except MySQLError:
                logger.warning("Database connection cleanup failed")
