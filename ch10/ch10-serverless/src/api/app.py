import json
import os
import uuid

import boto3
from tfaws_common import log, response

events = boto3.client("events")
BUS_NAME = os.environ["EVENT_BUS_NAME"]


def handler(event, context):
    route = event["routeKey"]

    if route == "GET /health":
        return response(200, {"status": "ok"})

    if route == "POST /orders":
        try:
            # An empty body counts as {}: an order with only an id.
            order = json.loads(event.get("body") or "{}")
        except json.JSONDecodeError:
            return response(400, {"message": "body must be valid JSON"})
        if not isinstance(order, dict):
            return response(400, {"message": "body must be a JSON object"})

        order["id"] = str(uuid.uuid4())

        result = events.put_events(
            Entries=[
                {
                    "EventBusName": BUS_NAME,
                    "Source": "tfaws.orders",
                    "DetailType": "OrderPlaced",
                    "Detail": json.dumps(order),
                }
            ]
        )
        if result["FailedEntryCount"]:
            log("failed to publish order", level="ERROR", order_id=order["id"])
            return response(500, {"message": "could not place order"})

        log("order placed", order_id=order["id"])
        return response(202, {"id": order["id"]})

    return response(404, {"message": "not found"})
