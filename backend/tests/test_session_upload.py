from fastapi.testclient import TestClient

from app.main import app


def test_upload_log_creates_session() -> None:
    client = TestClient(app)
    files = {"file": ("flight.bin", b"BIN-DATA", "application/octet-stream")}

    response = client.post("/api/logs/upload", files=files)

    assert response.status_code == 201
    body = response.json()
    assert body["file_name"] == "flight.bin"
    assert body["parse_status"] == "queued"
    assert body["vehicle_type"] == "Copter"
    assert "session_id" in body
