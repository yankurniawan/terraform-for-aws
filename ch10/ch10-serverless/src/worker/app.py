import json

from tfaws_common import log


def handler(event, context):
    failures = []

    for record in event["Records"]:
        try:
            message = json.loads(record["body"])
            order = message["detail"]
            log("processing order", order_id=order["id"])
        except Exception:
            # Only this message is retried; the rest of the batch succeeds.
            failures.append({"itemIdentifier": record["messageId"]})

    return {"batchItemFailures": failures}
