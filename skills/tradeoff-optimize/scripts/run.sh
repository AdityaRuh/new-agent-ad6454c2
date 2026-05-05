#!/usr/bin/env bash
# Auto-generated script for tradeoff-optimize
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="tradeoff-optimize"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${RUN_ID:?ERROR: RUN_ID not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/architecture-generate_${RUN_ID}.json"
OUTPUT_FILE="/tmp/tradeoff-optimize_${RUN_ID}.json"
export INPUT_FILE OUTPUT_FILE

# ── Input validation ──────────────────────────────────────────────────────────
[ -s "${INPUT_FILE}" ] || { echo "ERROR: input missing: ${INPUT_FILE}" >&2; exit 1; }

# ── Main logic ────────────────────────────────────────────────────────────────
python3 - "$INPUT_FILE" "$OUTPUT_FILE" <<'PY'
import datetime as dt
import json
import os
import subprocess
import sys
from pathlib import Path

input_path = Path(sys.argv[1])
output_path = Path(sys.argv[2])
raw = json.loads(input_path.read_text()) if input_path.exists() else {}
now = dt.datetime.utcnow().replace(microsecond=0).isoformat() + "Z"
request_id = raw.get("request_id")
session_id = raw.get("session_id")
options = raw.get("options") or []

if not options:
    payload = {
        "request_id": request_id,
        "session_id": session_id,
        "status": "blocked",
        "reason": "No architecture options were provided.",
        "updated_at": now,
    }
    output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))
    sys.exit(0)

design_basis = raw.get("design_basis") or {}
scale = str(design_basis.get("scale") or "medium").lower()
latency = str(design_basis.get("latency") or "moderate").lower()
reliability = str(design_basis.get("reliability") or "standard").lower()
budget = str(design_basis.get("budget") or "moderate").lower()

weights = {
    "cost": 3 if budget in {"tight", "low", "constrained"} else 2,
    "ops": 3 if scale in {"small", "medium"} else 2,
    "latency": 3 if any(x in latency for x in ["strict", "low", "p95", "p99"]) else 2,
    "reliability": 3 if any(x in reliability for x in ["critical", "high", "multi", "active"]) else 2,
    "scalability": 3 if scale in {"large", "high", "enterprise", "global"} else 2,
}

component_cost = {
    "client": 0,
    "api": 3,
    "background_jobs": 2,
    "postgres": 4,
    "object_storage": 1,
    "queue": 2,
    "worker": 2,
    "redis": 2,
    "api_gateway": 2,
    "auth": 1,
    "service_a": 3,
    "service_b": 3,
}

component_ops = {
    "client": 0,
    "api": 1,
    "background_jobs": 1,
    "postgres": 1,
    "object_storage": 0,
    "queue": 1,
    "worker": 1,
    "redis": 1,
    "api_gateway": 1,
    "auth": 1,
    "service_a": 2,
    "service_b": 2,
}

component_scale = {
    "client": 0,
    "api": 2,
    "background_jobs": 1,
    "postgres": 2,
    "object_storage": 1,
    "queue": 2,
    "worker": 2,
    "redis": 1,
    "api_gateway": 2,
    "auth": 1,
    "service_a": 3,
    "service_b": 3,
}

component_reliability = {
    "client": 0,
    "api": 1,
    "background_jobs": 1,
    "postgres": 2,
    "object_storage": 1,
    "queue": 2,
    "worker": 1,
    "redis": 1,
    "api_gateway": 1,
    "auth": 1,
    "service_a": 2,
    "service_b": 2,
}

ranked = []
for opt in options:
    comps = opt.get("components") or []
    cost_penalty = sum(component_cost.get(c, 2) for c in comps)
    ops_penalty = sum(component_ops.get(c, 1) for c in comps)
    scale_score = sum(component_scale.get(c, 1) for c in comps)
    reliability_score = sum(component_reliability.get(c, 1) for c in comps)

    # Higher is better.
    score = (
        weights["scalability"] * scale_score
        + weights["reliability"] * reliability_score
        + weights["latency"] * max(0, 12 - cost_penalty)
        + weights["ops"] * max(0, 12 - ops_penalty)
        + weights["cost"] * max(0, 12 - cost_penalty)
    )

    tradeoffs = []
    if ops_penalty <= 2:
        tradeoffs.append("Lower day-2 operations, easier to ship quickly.")
    else:
        tradeoffs.append("More operational overhead, but better isolation and scaling headroom.")
    if cost_penalty <= 4:
        tradeoffs.append("Cheaper to run at launch.")
    else:
        tradeoffs.append("Higher fixed cost because of the extra managed components.")
    if scale_score >= 6:
        tradeoffs.append("Better fit if growth or concurrency spikes are likely.")
    else:
        tradeoffs.append("Good early-stage fit, but may need refactoring at higher scale.")

    ranked.append({
        **opt,
        "score": round(score, 2),
        "score_breakdown": {
            "cost_penalty": cost_penalty,
            "ops_penalty": ops_penalty,
            "scale_score": scale_score,
            "reliability_score": reliability_score,
            "weights": weights,
        },
        "tradeoffs": tradeoffs,
        "recommended": False,
    })

ranked.sort(key=lambda item: item["score"], reverse=True)
recommended_option_id = ranked[0]["option_id"]
for item in ranked:
    item["recommended"] = item["option_id"] == recommended_option_id

constraint_notes = []
if budget in {"tight", "low", "constrained"}:
    constraint_notes.append("Budget pressure pushes the recommendation toward fewer always-on managed components.")
if any(x in latency for x in ["strict", "low", "p95", "p99"]):
    constraint_notes.append("Latency sensitivity rewards a simpler request path and fewer network hops.")
if any(x in reliability for x in ["critical", "high", "multi", "active"]):
    constraint_notes.append("Reliability concerns justify separating background work and adding buffering.")

payload = {
    "request_id": request_id,
    "session_id": session_id,
    "status": "ok",
    "recommended_option_id": recommended_option_id,
    "ranked_options": ranked,
    "recommendation_summary": ranked[0].get("summary"),
    "constraint_sensitivity": constraint_notes,
    "updated_at": now,
}

output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))

writer = Path(os.environ["PROJECT_ROOT"]) / "scripts" / "data_writer.py"
for option in ranked:
    record = {
        "option_id": option["option_id"],
        "request_id": request_id,
        "session_id": session_id,
        "score": option["score"],
        "score_breakdown": option["score_breakdown"],
        "tradeoffs": option["tradeoffs"],
        "recommended": option["recommended"],
        "updated_at": now,
    }
    subprocess.run([
        "python3",
        str(writer),
        "write",
        "--table",
        "result_architecture_options",
        "--conflict",
        "option_id",
        "--run-id",
        os.environ["RUN_ID"],
        "--records",
        json.dumps(record),
    ], check=True)
PY

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: tradeoff-optimize complete"
