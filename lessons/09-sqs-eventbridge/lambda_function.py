"""Lesson 9: SQS consumer with a poison-message tripwire.

- Normal message: processed and logged, SQS event source mapping
  deletes it from the queue on success.
- Message with {"poison": true}: raises intentionally, so the
  message is retried; after maxReceiveCount=3 SQS moves it to
  the dead-letter queue lesson9-queue-dlq.
"""

import json


def lambda_handler(event, context):
    records = event.get("Records", [])
    for record in records:
        body = record.get("body", "")
        print(f"Received message: {body}")
        try:
            payload = json.loads(body)
        except Exception:
            payload = {"raw": body}
        if isinstance(payload, dict) and payload.get("poison") is True:
            print("POISON message detected, failing intentionally")
            raise RuntimeError("poison message: intentional failure")
        print(f"Processed OK: {payload}")
    return {"statusCode": 200, "processed": len(records)}
