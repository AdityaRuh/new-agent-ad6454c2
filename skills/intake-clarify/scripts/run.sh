#!/usr/bin/env bash
# Auto-generated script for intake-clarify
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="intake-clarify"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${RUN_ID:?ERROR: RUN_ID not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/request_${RUN_ID}.json"
OUTPUT_FILE="/tmp/intake-clarify_${RUN_ID}.json"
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
request_id = raw.get("request_id") or raw.get("id") or f"req_{os.environ['RUN_ID']}"
session_id = raw.get("session_id") or raw.get("conversation_id") or f"sess_{os.environ['RUN_ID']}"
prompt = (raw.get("prompt") or raw.get("idea") or raw.get("message") or "").strip()
constraints = raw.get("constraints") or {}

critical = [
    ("scale", "What traffic or scale target should I optimize for (DAU, peak RPS, tenants, or data volume)?"),
    ("latency", "Do you have any latency or response-time target that must be preserved?"),
    ("reliability", "What availability or recovery target matters most?"),
    ("budget", "Is there a rough monthly infra budget or cost ceiling?"),
    ("cloud_preference", "Do you have a preferred cloud or a cloud to avoid?"),
]

missing_constraints = []
questions = []
for key, question in critical:
    value = constraints.get(key) if isinstance(constraints, dict) else None
    if value in (None, "", [], {}):
        missing_constraints.append(key)
        questions.append({
            "id": key,
            "question": question,
            "reason": f"{key} is needed to avoid guessing the architecture shape or cost profile.",
        })

questions = questions[:4]
status = "ready_for_design" if not missing_constraints else "needs_clarification"
normalized_request = {
    "request_id": request_id,
    "session_id": session_id,
    "source_trigger": raw.get("source_trigger") or raw.get("trigger") or "user_prompt",
    "channel": raw.get("channel") or raw.get("surface") or "web_app",
    "prompt": prompt,
    "constraints": constraints,
    "repo_refs": raw.get("repo_refs") or raw.get("repo_urls") or [],
    "doc_refs": raw.get("doc_refs") or raw.get("docs") or [],
    "prior_context": raw.get("prior_context") or {},
}

payload = {
    "request_id": request_id,
    "session_id": session_id,
    "status": status,
    "normalized_request": normalized_request,
    "missing_constraints": missing_constraints,
    "clarification_questions": questions,
    "routing": {
        "next_step": "architecture-generate" if status == "ready_for_design" else "wait_for_user",
        "can_proceed": status == "ready_for_design",
    },
    "updated_at": now,
}

output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))

subprocess.run([
    "python3",
    f"{os.environ['PROJECT_ROOT']}/scripts/data_writer.py",
    "write",
    "--table",
    "result_requests",
    "--conflict",
    "request_id",
    "--run-id",
    os.environ["RUN_ID"],
    "--records",
    json.dumps(payload),
], check=True)
PY

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: intake-clarify complete"
