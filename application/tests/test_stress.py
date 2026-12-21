from app import create_app


class TestConfig:
    TESTING = True
    STRESS_TEST_ENABLED = True
    STRESS_TEST_TOKEN = "test-token"
    STRESS_TEST_MAX_DURATION = 3
    STRESS_TEST_MAX_WORKERS = 2


def test_stress_requires_authorization():
    client = create_app(TestConfig).test_client()
    response = client.post("/api/stress", json={"duration_seconds": 1})
    assert response.status_code == 401


def test_stress_enforces_configured_limits(monkeypatch):
    from app.routes import stress

    called = []
    def record_start(*args):
        called.append(args)
        return {
            "status": "completed",
            "execution_duration_seconds": 1.0,
            "workers": args[1],
        }

    monkeypatch.setattr(stress.stress_manager, "start", record_start)
    client = create_app(TestConfig).test_client()
    headers = {"Authorization": "Bearer test-token"}
    response = client.post("/api/stress", json={"duration_seconds": 4}, headers=headers)
    assert response.status_code == 400
    response = client.post(
        "/api/stress", json={"duration_seconds": 1, "workers": 3}, headers=headers
    )
    assert response.status_code == 400
    assert called == []


def test_stress_returns_completion_and_duration(monkeypatch):
    from app.routes import stress

    monkeypatch.setattr(stress.stress_manager, "start", lambda *_args: {
        "status": "completed", "execution_duration_seconds": 1.02, "workers": 1,
    })
    client = create_app(TestConfig).test_client()
    response = client.post(
        "/api/stress",
        json={"duration_seconds": 1, "workers": 1},
        headers={"Authorization": "Bearer test-token"},
    )
    assert response.status_code == 200
    assert response.get_json()["execution_duration_seconds"] == 1.02


def test_stress_is_disabled_by_default():
    class DisabledConfig(TestConfig):
        STRESS_TEST_ENABLED = False

    response = create_app(DisabledConfig).test_client().post("/api/stress")
    assert response.status_code == 404
