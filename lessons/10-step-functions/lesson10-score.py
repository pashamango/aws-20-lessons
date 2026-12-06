"""Lesson 10 — scoring step (branch A of the lead pipeline).

Input: the triage output
    {"lead": {...}, "priority": "high", "score": 80,
     "branch": "A", "stage": "triage"}

Output: same fields plus scoring verdict
    {..., "scored": True, "score_band": "high" | "low",
     "verdict": "qualified" | "review", "stage": "score"}

Rule: score >= 50 -> band "high", verdict "qualified";
      score <  50 -> band "low",  verdict "review".
"""

import json


def lambda_handler(event, context):
    score = int(event.get("score", 0))
    if score >= 50:
        band, verdict = "high", "qualified"
    else:
        band, verdict = "low", "review"
    result = dict(event)
    result.update({"scored": True, "score_band": band,
                   "verdict": verdict, "stage": "score"})
    print("SCORE: " + json.dumps(result, ensure_ascii=False))
    return result
