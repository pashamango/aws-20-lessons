"""Lesson 10 — final response step of the lead pipeline.

Input: output of the previous step — either the score step
(branch A, has "scored": True and "verdict") or triage
directly (branch B, no "scored" field).

Output:
    {"statusCode": 200, "decision": <verdict | "direct">,
     "via": "scored" | "direct", "message": ...,
     "lead": {...}, "score": N, "stage": "respond"}
"""

import json


def lambda_handler(event, context):
    if event.get("scored"):
        via = "scored"
        decision = event.get("verdict", "review")
        message = "Lead %s: %s — contact within one business day." % (
            event.get("lead", {}).get("name", "?"), decision)
    else:
        via = "direct"
        decision = "direct"
        message = "Lead %s accepted (low priority) — answered in queue order." % (
            event.get("lead", {}).get("name", "?"),)
    result = {
        "statusCode": 200,
        "decision": decision,
        "via": via,
        "message": message,
        "lead": event.get("lead", {}),
        "score": event.get("score"),
        "stage": "respond",
    }
    print("RESPOND: " + json.dumps(result, ensure_ascii=False))
    return result
