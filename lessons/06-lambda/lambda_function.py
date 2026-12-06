import json
from datetime import datetime, timezone

import boto3

BUCKET = "hack-temple-lesson2-s3-20261205"
PREFIX = "lesson6/"

s3 = boto3.client("s3")


def handler(event, context):
    now = datetime.now(timezone.utc).isoformat()
    source = event.get("source", "manual") if isinstance(event, dict) else "manual"
    detail_type = event.get("detail-type", "") if isinstance(event, dict) else ""
    print(f"lesson6-hello invoked at {now} source={source} detail-type={detail_type}")
    print(f"event: {json.dumps(event)}")
    stamp = now.replace(":", "-").replace("+", "_")
    key = f"{PREFIX}{stamp}.json"
    body = {
        "lesson": 6,
        "function": "lesson6-hello",
        "time_utc": now,
        "source": source,
        "detail-type": detail_type,
    }
    s3.put_object(
        Bucket=BUCKET, Key=key, Body=json.dumps(body), ContentType="application/json"
    )
    print(f"wrote s3://{BUCKET}/{key}")
    return {"statusCode": 200, "body": "hello from lesson 6"}
