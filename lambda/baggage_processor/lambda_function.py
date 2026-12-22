import json
import logging
import os

import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

sns = boto3.client("sns")
TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]


def get_string(image, attribute):
    return image.get(attribute, {}).get("S", "")


def process_record(record):
    event_name = record["eventName"]

    if event_name not in ("INSERT", "MODIFY"):
        return

    dynamodb = record["dynamodb"]
    new_image = dynamodb["NewImage"]
    old_image = dynamodb.get("OldImage", {})

    bag_tag = get_string(new_image, "bag_tag")
    flight = get_string(new_image, "flight")
    origin = get_string(new_image, "origin")
    destination = get_string(new_image, "destination")
    new_status = get_string(new_image, "status")
    old_status = get_string(old_image, "status")

    if not bag_tag or not new_status:
        raise ValueError("Missing required baggage attributes")

    if event_name == "MODIFY" and old_status == new_status:
        logger.info("Baggage status unchanged; skipping notification")
        return

    if event_name == "INSERT":
        subject = "SkyTrack - Baggage Registered"
    else:
        subject = "SkyTrack - Baggage Status Updated"

    message = {
        "service": "SkyTrack",
        "event_id": record["eventID"],
        "event_type": event_name,
        "bag_tag": bag_tag,
        "flight": flight,
        "origin": origin,
        "destination": destination,
        "previous_status": old_status or None,
        "current_status": new_status
    }

    response = sns.publish(
        TopicArn=TOPIC_ARN,
        Subject=subject,
        Message=json.dumps(message, indent=2)
    )

    logger.info(
        "Notification published successfully. MessageId: %s",
        response["MessageId"]
    )


def lambda_handler(event, context):
    failures = []
    records = event.get("Records", [])

    logger.info("Received %s stream records", len(records))

    for record in records:
        try:
            process_record(record)

        except Exception:
            sequence_number = record["dynamodb"]["SequenceNumber"]

            logger.exception(
                "Failed to process stream record: %s",
                sequence_number
            )

            failures.append({
                "itemIdentifier": sequence_number
            })

            # Stop processing to preserve ordering during retries.
            break

    logger.info(
        "Batch processing finished. Reported failures: %s",
        len(failures)
    )

    return {
        "batchItemFailures": failures
    }