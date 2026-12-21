from unittest.mock import patch

from app.services import database_service


def test_database_endpoint_returns_connection_status(client):
    with patch("app.routes.database.check_database", return_value={
        "status": "connected", "response_time_ms": 4.5,
    }) as check:
        response = client.get("/api/database")
    assert response.status_code == 200
    assert response.get_json()["status"] == "connected"
    check.assert_called_once()


def test_database_endpoint_hides_failures(client):
    with patch("app.routes.database.check_database", return_value={
        "status": "unavailable", "response_time_ms": 2.0,
    }):
        response = client.get("/api/database")
    assert response.status_code == 503
    assert "password" not in response.get_data(as_text=True)


def test_database_service_uses_application_secret_and_closes_connection():
    class FakeCursor:
        query = None

        def __enter__(self):
            return self

        def __exit__(self, *_args):
            return False

        def execute(self, query):
            self.query = query

        def fetchone(self):
            return {"1": 1}

    class FakeConnection:
        closed = False
        cursor_instance = FakeCursor()

        def cursor(self):
            return self.cursor_instance

        def close(self):
            self.closed = True

    credentials = {
        "username": "restricted_app_user",
        "password": "mocked-password",
        "host": "db.internal",
        "port": 3306,
        "database": "operations",
    }
    connection = FakeConnection()
    with patch.object(database_service, "get_database_secret", return_value=credentials), \
         patch.object(database_service.pymysql, "connect", return_value=connection) as connect:
        result = database_service.check_database({"DB_CONNECT_TIMEOUT": 2})

    assert result["status"] == "connected"
    assert connection.cursor_instance.query == "SELECT 1"
    assert connection.closed is True
    assert connect.call_args.kwargs["user"] == "restricted_app_user"
    assert connect.call_args.kwargs["connect_timeout"] == 2
