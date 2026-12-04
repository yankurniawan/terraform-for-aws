"""Helpers shared by the orders functions."""

import json
from datetime import datetime, timezone


def log(message, level="INFO", **fields):
    """Write one log line in the JSON shape Lambda expects."""
    print(
        json.dumps(
            {
                "timestamp": datetime.now(timezone.utc).isoformat(),
                "level": level,
                "message": message,
                **fields,
            }
        )
    )


def response(status, body):
    """Build an HTTP API response."""
    return {
        "statusCode": status,
        "headers": {"content-type": "application/json"},
        "body": json.dumps(body),
    }
