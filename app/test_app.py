from app.app import create_app


def test_index_returns_service_status():
    response = create_app().test_client().get("/")

    assert response.status_code == 200
    assert response.get_json() == {"service": "cicd-practice", "status": "ok"}


def test_health_endpoint_is_healthy():
    response = create_app().test_client().get("/health")

    assert response.status_code == 200
    assert response.get_json() == {"status": "healthy"}
