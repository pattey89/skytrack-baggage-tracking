import importlib.util
import json
from pathlib import Path
from unittest.mock import Mock

import boto3
import pytest


@pytest.fixture
def processor(monkeypatch):
    monkeypatch.setenv(
        "SNS_TOPIC_ARN",
        "arn:aws:sns:us-east-1:123456789012:skytrack-test"
    )

    mock_sns = Mock()
    mock_sns.publish.return_value = {
        "MessageId": "test-message-001"
    }

    monkeypatch.setattr(
        boto3, "client", lambda *args, **kwargs: mock_sns
    )

    function_path = (
        Path(__file__).resolve().parents[1]
        / "lambda"
        / "baggage_processor"
        / "lambda_function.py"
    )

    spec = importlib.util.spec_from_file_location(
        "baggage_processor", function_path
    )

    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)

    return module, mock_sns


def make_image(status):
    return {
        "bag_tag": {"S": "BAG-TEST-001"},
        "flight": {"S": "DL2026"},
        "origin": {"S": "ATL"},
        "destination": {"S": "PVD"},
        "status": {"S": status}
    }


def make_record(
    event_name,
    new_status=None,
    old_status=None,
    sequence="1001"
):
    record = {
        "eventID": f"test-event-{sequence}",
        "eventName": event_name,
        "dynamodb": {
            "SequenceNumber": sequence
        }
    }

    if new_status is not None:
        record["dynamodb"]["NewImage"] = make_image(
            new_status
        )

    if old_status is not None:
        record["dynamodb"]["OldImage"] = make_image(
            old_status
        )

    return record


def test_baggage_registration(processor):
    module, mock_sns = processor

    event = {
        "Records": [
            make_record("INSERT", "Checked In")
        ]
    }

    result = module.lambda_handler(event, None)

    assert result == {"batchItemFailures": []}
    mock_sns.publish.assert_called_once()

    arguments = mock_sns.publish.call_args.kwargs
    message = json.loads(arguments["Message"])

    assert arguments["TopicArn"] == module.TOPIC_ARN
    assert arguments["Subject"] == (
        "SkyTrack - Baggage Registered"
    )
    assert message["bag_tag"] == "BAG-TEST-001"
    assert message["current_status"] == "Checked In"
    assert message["previous_status"] is None


def test_baggage_status_change(processor):
    module, mock_sns = processor

    event = {
        "Records": [
            make_record("MODIFY", "Arrived", "Loaded")
        ]
    }

    result = module.lambda_handler(event, None)

    assert result == {"batchItemFailures": []}
    mock_sns.publish.assert_called_once()

    arguments = mock_sns.publish.call_args.kwargs
    message = json.loads(arguments["Message"])

    assert arguments["Subject"] == (
        "SkyTrack - Baggage Status Updated"
    )
    assert message["previous_status"] == "Loaded"
    assert message["current_status"] == "Arrived"


def test_unchanged_status_ignored(processor):
    module, mock_sns = processor

    event = {
        "Records": [
            make_record("MODIFY", "Loaded", "Loaded")
        ]
    }

    result = module.lambda_handler(event, None)

    assert result == {"batchItemFailures": []}
    mock_sns.publish.assert_not_called()


def test_deleted_record_ignored(processor):
    module, mock_sns = processor

    event = {
        "Records": [
            make_record("REMOVE", old_status="Delivered")
        ]
    }

    result = module.lambda_handler(event, None)

    assert result == {"batchItemFailures": []}
    mock_sns.publish.assert_not_called()


def test_sns_failure_reported(processor):
    module, mock_sns = processor

    mock_sns.publish.side_effect = Exception(
        "Simulated SNS failure"
    )

    event = {
        "Records": [
            make_record(
                "INSERT", "Checked In", sequence="1001"
            ),
            make_record(
                "INSERT", "Checked In", sequence="1002"
            )
        ]
    }

    result = module.lambda_handler(event, None)

    assert result == {
        "batchItemFailures": [
            {"itemIdentifier": "1001"}
        ]
    }

    # Later records must not be processed after failure.
    mock_sns.publish.assert_called_once()
    