"""Lesson 10 — triage step of the lead pipeline.

Input:
    {"lead": {"name": ..., "email": ..., "company": ...},
     "priority": "high" | "low"}

Output (this is what the Choice state branches on):
    {"lead": {...}, "priority": ..., "score": 80 | 30,
     "branch": "A" | "B", "stage": "triage"}

Rule (fixed in the record, deterministic, no external calls):
  priority "high" -> score 80, branch "A" (needs scoring);
  anything else   -> score 30, branch "B" (respond directly).
"""

import json


def lambda_handler(event, context):
    lead = event.get("lead", {})
    priority = event.get("priority", "low")
    if priority == "high":
        score, branch = 80, "A"
    else:
        score, branch = 30, "B"
    result = {
        "lead": lead,
        "priority": priority,
        "score": score,
        "branch": branch,
        "stage": "triage",
    }
    print("TRIAGE: " + json.dumps(result, ensure_ascii=False))
    return result
