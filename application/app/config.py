"""Environment-backed application configuration."""

import os

if os.getenv("APP_ENV", "production").lower() == "development":
    from dotenv import load_dotenv

    load_dotenv()


class Config:
    AWS_REGION = os.getenv("AWS_REGION", "us-east-1")
    DB_SECRET_ARN = os.getenv("DB_SECRET_ARN", "")
    APPLICATION_LOG_FILE = os.getenv("APPLICATION_LOG_FILE", "")
    SECRET_CACHE_TTL = int(os.getenv("SECRET_CACHE_TTL", "300"))
    AWS_API_TIMEOUT = float(os.getenv("AWS_API_TIMEOUT", "3"))
    APP_ENV = os.getenv("APP_ENV", "production")
    STRESS_TEST_ENABLED = os.getenv("STRESS_TEST_ENABLED", "false").lower() == "true"
    STRESS_TEST_TOKEN = os.getenv("STRESS_TEST_TOKEN", "")
    # Hard ceilings remain enforced even if deployment configuration is too high.
    STRESS_TEST_MAX_DURATION = max(1, min(int(os.getenv("STRESS_TEST_MAX_DURATION", "30")), 30))
    STRESS_TEST_MAX_WORKERS = max(1, min(int(os.getenv("STRESS_TEST_MAX_WORKERS", "2")), 2))
    DB_CONNECT_TIMEOUT = float(os.getenv("DB_CONNECT_TIMEOUT", "3"))
    METADATA_TIMEOUT = float(os.getenv("METADATA_TIMEOUT", "1"))
