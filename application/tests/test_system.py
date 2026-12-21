from unittest.mock import patch


def test_system_metrics_endpoint(client):
    metrics = {
        "status": "available", "cpu_percent": 10.0,
        "memory_percent": 40.0, "memory_available_bytes": 1000,
        "disk_percent": 50.0, "disk_free_bytes": 2000,
    }
    with patch("app.routes.system.get_system_metrics", return_value=metrics):
        response = client.get("/api/system")
    assert response.status_code == 200
    assert response.get_json() == metrics


def test_secret_manager_caches_mocked_response(monkeypatch):
    from app.services import secrets_manager

    class FakeClient:
        calls = 0

        def get_secret_value(self, **_kwargs):
            self.calls += 1
            return {"SecretString": '{"username":"app","password":"safe",'
                    '"host":"db.internal","port":3306,"database":"ops"}'}

    fake_client = FakeClient()
    client_options = {}

    def create_fake_client(*args, **kwargs):
        client_options["service"] = args[0]
        client_options.update(kwargs)
        return fake_client

    monkeypatch.setattr(secrets_manager.boto3, "client", create_fake_client)
    monkeypatch.setattr(secrets_manager, "_cached_secret", None)
    monkeypatch.setattr(secrets_manager, "_cache_expiry", 0)
    monkeypatch.setattr(secrets_manager, "_cached_identifier", None)
    config = {"DB_SECRET_ARN": "arn:aws:secretsmanager:us-east-1:123456789012:secret:test",
              "SECRET_CACHE_TTL": 60, "AWS_REGION": "us-east-1",
              "AWS_API_TIMEOUT": 2}
    assert secrets_manager.get_database_secret(config)["username"] == "app"
    assert secrets_manager.get_database_secret(config)["password"] == "safe"
    assert fake_client.calls == 1
    assert client_options["service"] == "secretsmanager"
    assert client_options["region_name"] == "us-east-1"
    assert client_options["config"].connect_timeout == 2
    assert client_options["config"].read_timeout == 2
