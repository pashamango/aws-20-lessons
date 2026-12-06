"""Lesson 8: leads API backed by DynamoDB (lesson8-leads).

Routes (Lambda proxy integration, REST API lesson7-api):
  POST /leads                 create a lead (body: name, email, status?, lead_id?)
  GET  /leads/{id}            read one lead by lead_id
  GET  /leads/search?email=   find leads by email via GSI email-index

Table: lesson8-leads, partition key lead_id (S), on-demand.
GSI: email-index, partition key email (S), ProjectionType ALL.
"""

import json
import uuid
from datetime import datetime, timezone

import boto3
from botocore.exceptions import ClientError

TABLE_NAME = "lesson8-leads"
EMAIL_INDEX = "email-index"

dynamodb = boto3.resource("dynamodb", region_name="us-east-2")
table = dynamodb.Table(TABLE_NAME)


def _resp(status, payload):
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(payload),
    }


def _create_lead(event):
    try:
        body = json.loads(event.get("body") or "{}")
    except json.JSONDecodeError:
        return _resp(400, {"error": "invalid JSON body"})
    if not isinstance(body, dict):
        return _resp(400, {"error": "body must be a JSON object"})
    name = body.get("name")
    email = body.get("email")
    if not name or not email:
        return _resp(400, {"error": "name and email are required"})
    item = {
        "lead_id": body.get("lead_id") or uuid.uuid4().hex[:12],
        "name": name,
        "email": email,
        "status": body.get("status") or "new",
        "created_at": datetime.now(timezone.utc).isoformat(),
    }
    try:
        table.put_item(
            Item=item, ConditionExpression="attribute_not_exists(lead_id)"
        )
    except ClientError as e:
        if e.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return _resp(409, {"error": "lead_id already exists"})
        raise
    return _resp(200, item)


def _get_lead(event):
    lead_id = (event.get("pathParameters") or {}).get("id")
    if not lead_id:
        return _resp(400, {"error": "missing lead id"})
    result = table.get_item(Key={"lead_id": lead_id})
    item = result.get("Item")
    if not item:
        return _resp(404, {"error": "lead not found"})
    return _resp(200, item)


def _search_leads(event):
    params = event.get("queryStringParameters") or {}
    email = params.get("email")
    if not email:
        return _resp(400, {"error": "query param email is required"})
    result = table.query(
        IndexName=EMAIL_INDEX,
        KeyConditionExpression="email = :e",
        ExpressionAttributeValues={":e": email},
    )
    return _resp(200, {"items": result.get("Items", []),
                        "count": result.get("Count", 0)})


def handler(event, context):
    method = event.get("httpMethod")
    resource = event.get("resource")
    if method == "POST" and resource == "/leads":
        return _create_lead(event)
    if method == "GET" and resource == "/leads/{id}":
        return _get_lead(event)
    if method == "GET" and resource == "/leads/search":
        return _search_leads(event)
    return _resp(404, {"error": "unknown route"})
