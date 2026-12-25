import os
import boto3

from datetime import datetime, timezone
from flask import Flask, request, jsonify, render_template
from botocore.exceptions import ClientError

app = Flask(__name__)


# ==========================================
# DYNAMODB CONFIGURATION
# ==========================================

def get_table():
    dynamodb = boto3.resource(
        "dynamodb",
        region_name=os.getenv("AWS_REGION", "us-east-1")
    )

    return dynamodb.Table(
        os.getenv("DYNAMODB_TABLE", "skytrack-dev-baggage")
    )


def utc_timestamp():
    return datetime.now(timezone.utc).isoformat()


# ==========================================
# AWS ERROR HANDLING
# ==========================================

@app.errorhandler(ClientError)
def handle_aws_error(error):
    app.logger.error(
        "DynamoDB operation failed: %s",
        error.response["Error"]["Code"]
    )

    return jsonify({
        "error": "Database operation failed"
    }), 503


# ==========================================
# HOME ENDPOINT
# ==========================================

@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "application": "SkyTrack Airline Baggage Tracking",
        "status": "running",
        "message": "Welcome to SkyTrack API"
    }), 200


# ==========================================
# DASHBOARD ENDPOINT
# ==========================================

@app.route("/dashboard", methods=["GET"])
def dashboard():
    """Render the SkyTrack baggage operations dashboard."""
    return render_template("dashboard.html")


# ==========================================
# HEALTH CHECK
# ==========================================

@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "service": "skytrack-api",
        "timestamp": utc_timestamp()
    }), 200


# ==========================================
# GET ALL BAGS
# ==========================================

@app.route("/bags", methods=["GET"])
def get_all_bags():
    table = get_table()

    response = table.scan()
    bags = response.get("Items", [])

    while "LastEvaluatedKey" in response:
        response = table.scan(
            ExclusiveStartKey=response["LastEvaluatedKey"]
        )
        bags.extend(response.get("Items", []))

    return jsonify({
        "total_bags": len(bags),
        "bags": bags
    }), 200


# ==========================================
# REGISTER NEW BAG
# ==========================================

@app.route("/bags", methods=["POST"])
def register_bag():
    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({
            "error": "A JSON object is required"
        }), 400

    required_fields = [
        "bag_tag",
        "flight",
        "origin",
        "destination"
    ]

    for field in required_fields:
        if not isinstance(data.get(field), str) or not data[field].strip():
            return jsonify({
                "error": f"{field} is required"
            }), 400

    bag_tag = data["bag_tag"].strip()

    new_bag = {
        "bag_tag": bag_tag,
        "flight": data["flight"].strip(),
        "origin": data["origin"].strip().upper(),
        "destination": data["destination"].strip().upper(),
        "status": "Checked In",
        "history": [
            {
                "status": "Checked In",
                "timestamp": utc_timestamp()
            }
        ]
    }

    try:
        get_table().put_item(
            Item=new_bag,
            ConditionExpression="attribute_not_exists(bag_tag)"
        )

    except ClientError as error:
        if error.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return jsonify({
                "error": "Bag already exists"
            }), 409

        raise

    return jsonify({
        "message": "Bag registered successfully",
        "bag": new_bag
    }), 201


# ==========================================
# TRACK BAG BY TAG
# ==========================================

@app.route("/bags/<bag_tag>", methods=["GET"])
def track_bag(bag_tag):
    response = get_table().get_item(
        Key={"bag_tag": bag_tag},
        ConsistentRead=True
    )

    bag = response.get("Item")

    if bag is None:
        return jsonify({
            "error": "Bag not found"
        }), 404

    return jsonify({
        "bag_tag": bag["bag_tag"],
        "flight": bag["flight"],
        "origin": bag["origin"],
        "destination": bag["destination"],
        "current_status": bag["status"],
        "history": bag["history"]
    }), 200


# ==========================================
# UPDATE BAG STATUS
# ==========================================

@app.route("/bags/<bag_tag>/status", methods=["PUT"])
def update_bag_status(bag_tag):
    table = get_table()

    existing = table.get_item(
        Key={"bag_tag": bag_tag},
        ConsistentRead=True
    )

    if "Item" not in existing:
        return jsonify({
            "error": "Bag not found"
        }), 404

    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({
            "error": "A JSON object is required"
        }), 400

    new_status = data.get("status")

    allowed_statuses = [
        "Checked In",
        "Screened",
        "Loaded",
        "In Transit",
        "Arrived",
        "Delivered"
    ]

    if new_status not in allowed_statuses:
        return jsonify({
            "error": "Invalid baggage status",
            "allowed_statuses": allowed_statuses
        }), 400

    history_entry = {
        "status": new_status,
        "timestamp": utc_timestamp()
    }

    try:
        response = table.update_item(
            Key={"bag_tag": bag_tag},
            UpdateExpression=(
                "SET #s = :status, "
                "#h = list_append("
                "if_not_exists(#h, :empty), :entry)"
            ),
            ExpressionAttributeNames={
                "#s": "status",
                "#h": "history"
            },
            ExpressionAttributeValues={
                ":status": new_status,
                ":entry": [history_entry],
                ":empty": []
            },
            ConditionExpression="attribute_exists(bag_tag)",
            ReturnValues="ALL_NEW"
        )

    except ClientError as error:
        if error.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return jsonify({
                "error": "Bag not found"
            }), 404

        raise

    updated_bag = response["Attributes"]

    return jsonify({
        "message": "Baggage status updated",
        "bag_tag": bag_tag,
        "current_status": updated_bag["status"],
        "history": updated_bag["history"]
    }), 200


# ==========================================
# START APPLICATION
# ==========================================

if __name__ == "__main__":
    app.run(
        host="0.0.0.0",
        port=5000,
        debug=False
    )