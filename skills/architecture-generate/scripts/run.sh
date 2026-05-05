#!/usr/bin/env bash
# Auto-generated script for architecture-generate
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="architecture-generate"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${RUN_ID:?ERROR: RUN_ID not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/intake-clarify_${RUN_ID}.json"
OUTPUT_FILE="/tmp/architecture-generate_${RUN_ID}.json"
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
status = raw.get("status")
normalized = raw.get("normalized_request") or {}
constraints = normalized.get("constraints") or {}

if status != "ready_for_design":
    payload = {
        "request_id": request_id,
        "session_id": session_id,
        "status": "blocked",
        "reason": "Clarification is still required before generating architecture options.",
        "missing_constraints": raw.get("missing_constraints") or [],
        "updated_at": now,
    }
    output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))
    sys.exit(0)

scale = str(constraints.get("scale") or constraints.get("traffic") or "medium").lower()
latency = str(constraints.get("latency") or "moderate").lower()
reliability = str(constraints.get("reliability") or "standard").lower()
budget = str(constraints.get("budget") or "moderate").lower()
cloud = str(constraints.get("cloud_preference") or "cloud_agnostic").lower()

nontrivial = any(token in " ".join([scale, latency, reliability, budget]) for token in ["high", "strict", "critical", "large", "enterprise", "p95", "p99", "low"])
option_templates = [
    {
        "option_id": f"{request_id}-opt-1",
        "name": "Modular monolith + managed database",
        "components": ["client", "api", "background_jobs", "postgres", "object_storage"],
        "summary": "Single deployable application with clear module boundaries, async jobs only where needed, and one managed relational database.",
        "best_for": ["lower ops burden", "fast iteration", "tight budget"],
    },
    {
        "option_id": f"{request_id}-opt-2",
        "name": "Web/API split + worker queue",
        "components": ["client", "api", "queue", "worker", "postgres", "redis", "object_storage"],
        "summary": "Separate request path from background processing so the core app stays responsive as traffic and asynchronous work grow.",
        "best_for": ["balanced scale", "moderate reliability", "clear async workflows"],
    },
    {
        "option_id": f"{request_id}-opt-3",
        "name": "Service-oriented split with event flow",
        "components": ["client", "api_gateway", "auth", "service_a", "service_b", "queue", "worker", "postgres", "redis", "object_storage"],
        "summary": "Split the system into a few bounded services and let events/queues absorb heavier processing and cross-domain coordination.",
        "best_for": ["higher scale", "team autonomy", "fault isolation"],
    },
]

if not nontrivial:
    option_templates = option_templates[:2]

cloud_note = {
    "cloud_agnostic": "Keep the design portable across major clouds by favoring managed equivalents and avoiding provider-specific lock-in.",
    "aws": "Bias toward AWS-native managed services and region-aware cost choices.",
    "gcp": "Bias toward GCP-managed primitives and simpler autoscaling paths.",
    "azure": "Bias toward Azure-managed equivalents and identity-friendly defaults.",
}.get(cloud, "Keep the design portable across major clouds.")

options = []
for idx, template in enumerate(option_templates, start=1):
    components = template["components"][:]
    assumptions = [
        f"Traffic and reliability need are interpreted as {scale} / {reliability}.",
        f"Latency target is treated as {latency}; no low-latency specialist services are introduced unless clearly warranted.",
        f"Budget posture is {budget}, so the design stays minimally sufficient.",
        cloud_note,
    ]
    risks = [
        "Pricing and sizing are rough estimates and should be re-checked before committing.",
        "If usage grows faster than expected, the split point may need to move earlier.",
    ]
    if idx == 1:
        risks.insert(0, "Background workload can contend with the main app if async volume becomes dominant.")
    elif idx == 3:
        risks.insert(0, "Operational overhead rises quickly if service boundaries are not already clear.")
    options.append({
        **template,
        "summary": template["summary"],
        "components": components,
        "assumptions": assumptions,
        "risks": risks,
        "confidence": 0.84 if idx == 1 else (0.74 if idx == 2 else 0.61),
        "recommended": False,
        "tradeoff_notes": [],
    })

payload = {
    "request_id": request_id,
    "session_id": session_id,
    "status": "ok",
    "design_basis": {
        "scale": scale,
        "latency": latency,
        "reliability": reliability,
        "budget": budget,
        "cloud_preference": cloud,
    },
    "options": options,
    "updated_at": now,
}

output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))

writer = Path(os.environ["PROJECT_ROOT"]) / "scripts" / "data_writer.py"
for option in options:
    record = {
        "option_id": option["option_id"],
        "request_id": request_id,
        "session_id": session_id,
        "name": option["name"],
        "summary": option["summary"],
        "components": option["components"],
        "assumptions": option["assumptions"],
        "risks": option["risks"],
        "confidence": option["confidence"],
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

echo "OK: architecture-generate complete"
