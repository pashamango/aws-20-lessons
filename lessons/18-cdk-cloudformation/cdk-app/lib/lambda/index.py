import json
import os
import boto3

dynamodb = boto3.resource("dynamodb")
TABLE = os.environ["TABLE_NAME"]

def handler(event, context):
    method = event.get("httpMethod", "")
    path = event.get("path", "")
    if method == "GET" and path == "/hello":
        return {"statusCode": 200, "body": json.dumps({"message": "hello from lesson 18", "lesson": 18})}
    if method == "POST" and path == "/leads":
        try:
            body = json.loads(event.get("body") or "{}")
        except json.JSONDecodeError:
            return {"statusCode": 400, "body": json.dumps({"error": "invalid json"})}
        lead_id = body.get("lead_id")
        if not lead_id:
            return {"statusCode": 400, "body": json.dumps({"error": "lead_id required"})}
        table = dynamodb.Table(TABLE)
        if table.get_item(Key={"lead_id": lead_id}).get("Item"):
            return {"statusCode": 409, "body": json.dumps({"error": "lead exists"})}
        table.put_item(Item={"lead_id": lead_id, "name": body.get("name", ""), "email": body.get("email", "")})
        return {"statusCode": 200, "body": json.dumps({"lead_id": lead_id, "stored": True})}
    if method == "GET" and path.startswith("/leads/"):
        lead_id = path.split("/leads/")[1]
        item = dynamodb.Table(TABLE).get_item(Key={"lead_id": lead_id}).get("Item")
        if not item:
            return {"statusCode": 404, "body": json.dumps({"error": "not found"})}
        return {"statusCode": 200, "body": json.dumps(item)}
    return {"statusCode": 404, "body": json.dumps({"error": "not found"})}
