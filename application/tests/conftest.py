import pytest

from app import create_app


class TestConfig:
    TESTING = True
    AWS_REGION = "us-east-1"
    DB_SECRET_ARN = ""
    SECRET_CACHE_TTL = 300
    AWS_API_TIMEOUT = 1
    STRESS_TEST_ENABLED = False
    STRESS_TEST_TOKEN = ""
    STRESS_TEST_MAX_DURATION = 30
    STRESS_TEST_MAX_WORKERS = 2
    DB_CONNECT_TIMEOUT = 1
    METADATA_TIMEOUT = 1


@pytest.fixture
def client():
    return create_app(TestConfig).test_client()
