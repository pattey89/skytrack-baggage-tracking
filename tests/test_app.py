import boto3
import pytest

from moto import mock_aws
from app import app, utc_timestamp


# ==========================================
# MOCK DYNAMODB TEST ENVIRONMENT
# ==========================================

@pytest.fixture
def client(monkeypatch):
    monkeypatch.setenv("AWS_REGION", "us-east-1")
    monkeypatch.setenv(
        "DYNAMODB_TABLE",
        "skytrack-test-baggage"
    )

    with mock_aws():
        dynamodb = boto3.resource(
            "dynamodb",
            region_name="us-east-1"
        )

        table = dynamodb.create_table(
            TableName="skytrack-test-baggage",
            KeySchema=[
                {
                    "AttributeName": "bag_tag",
                    "KeyType": "HASH"
                }
            ],
            AttributeDefinitions=[
                {
                    "AttributeName": "bag_tag",
                    "AttributeType": "S"
                }
            ],
            BillingMode="PAY_PER_REQUEST"
        )

        table.put_item(
            Item={
                "bag_tag": "BAG-10045",
                "flight": "DL1254",
                "origin": "ATL",
                "destination": "JFK",
                "status": "Loaded",
                "history": [
                    {
                        "status": "Checked In",
                        "timestamp": utc_timestamp()
                    },
                    {
                        "status": "Loaded",
                        "timestamp": utc_timestamp()
                    }
                ]
            }
        )

        with app.test_client() as test_client:
            yield test_client


# ==========================================
# TEST 1: HEALTH CHECK
# ==========================================

def test_health_check(client):
    response = client.get("/health")

    assert response.status_code == 200

    data = response.get_json()
    assert data["status"] == "healthy"


# ==========================================
# TEST 2: TRACK EXISTING BAG
# ==========================================

def test_track_existing_bag(client):
    response = client.get("/bags/BAG-10045")

    assert response.status_code == 200

    data = response.get_json()
    assert data["bag_tag"] == "BAG-10045"
    assert data["flight"] == "DL1254"
    assert data["current_status"] == "Loaded"


# ==========================================
# TEST 3: TRACK NONEXISTENT BAG
# ==========================================

def test_track_nonexistent_bag(client):
    response = client.get("/bags/BAG-99999")

    assert response.status_code == 404

    data = response.get_json()
    assert data["error"] == "Bag not found"


# ==========================================
# TEST 4: REGISTER NEW BAG
# ==========================================

def test_register_new_bag(client):
    new_bag = {
        "bag_tag": "BAG-20001",
        "flight": "DL200",
        "origin": "ATL",
        "destination": "LAX"
    }

    response = client.post("/bags", json=new_bag)

    assert response.status_code == 201

    data = response.get_json()
    assert data["message"] == "Bag registered successfully"
    assert data["bag"]["bag_tag"] == "BAG-20001"
    assert data["bag"]["status"] == "Checked In"

    # Verify the registered record can be retrieved.
    tracked = client.get("/bags/BAG-20001")

    assert tracked.status_code == 200
    assert tracked.get_json()["current_status"] == "Checked In"


# ==========================================
# TEST 5: REJECT DUPLICATE BAG
# ==========================================

def test_duplicate_bag(client):
    duplicate_bag = {
        "bag_tag": "BAG-10045",
        "flight": "DL1254",
        "origin": "ATL",
        "destination": "JFK"
    }

    response = client.post("/bags", json=duplicate_bag)

    assert response.status_code == 409

    data = response.get_json()
    assert data["error"] == "Bag already exists"


# ==========================================
# TEST 6: UPDATE BAG STATUS
# ==========================================

def test_update_bag_status(client):
    response = client.put(
        "/bags/BAG-10045/status",
        json={"status": "Arrived"}
    )

    assert response.status_code == 200

    data = response.get_json()
    assert data["current_status"] == "Arrived"
    assert data["history"][-1]["status"] == "Arrived"

    # Verify the updated status was stored.
    tracked = client.get("/bags/BAG-10045")

    assert tracked.status_code == 200
    assert tracked.get_json()["current_status"] == "Arrived"
    assert len(tracked.get_json()["history"]) == 3


# ==========================================
# TEST 7: REJECT INVALID BAG STATUS
# ==========================================

def test_invalid_bag_status(client):
    response = client.put(
        "/bags/BAG-10045/status",
        json={"status": "Missing"}
    )

    assert response.status_code == 400

    data = response.get_json()
    assert data["error"] == "Invalid baggage status"

    # Verify invalid updates do not modify stored data.
    tracked = client.get("/bags/BAG-10045")

    assert tracked.get_json()["current_status"] == "Loaded"
    assert len(tracked.get_json()["history"]) == 2


# ==========================================
# TEST 8: DASHBOARD PAGE
# ==========================================

def test_dashboard_page(client):
    response = client.get("/dashboard")

    assert response.status_code == 200
    assert response.mimetype == "text/html"

    assert b"SkyTrack" in response.data
    assert b"passenger-panel" in response.data
    assert b"staff-panel" in response.data


# ==========================================
# TEST 9: DASHBOARD CSS
# ==========================================

def test_dashboard_css(client):
    response = client.get("/static/dashboard.css")

    assert response.status_code == 200
    assert response.mimetype == "text/css"
    assert len(response.data) > 0


# ==========================================
# TEST 10: DASHBOARD JAVASCRIPT
# ==========================================

def test_dashboard_javascript(client):
    response = client.get("/static/dashboard.js")

    assert response.status_code == 200

    assert response.mimetype in (
        "text/javascript",
        "application/javascript"
    )

    assert b"DOMContentLoaded" in response.data
    assert b"apiRequest" in response.data