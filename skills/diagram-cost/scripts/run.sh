#!/usr/bin/env bash
# Auto-generated script for diagram-cost
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="diagram-cost"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${RUN_ID:?ERROR: RUN_ID not set}"
: "${CLOUD_API_TOKEN:?ERROR: CLOUD_API_TOKEN not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/tradeoff-optimize_${RUN_ID}.json"
OUTPUT_FILE="/tmp/diagram-cost_${RUN_ID}.json"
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
ranked = raw.get("ranked_options") or []

if not ranked:
    payload = {
        "request_id": request_id,
        "session_id": session_id,
        "status": "blocked",
        "reason": "No ranked options were provided.",
        "updated_at": now,
    }
    output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))
    sys.exit(0)

provider_multiplier = {"aws": 1.00, "gcp": 0.95, "azure": 1.08}
base_component_cost = {
    "client": 0,
    "api": 35,
    "background_jobs": 18,
    "postgres": 95,
    "object_storage": 8,
    "queue": 12,
    "worker": 18,
    "redis": 22,
    "api_gateway": 18,
    "auth": 12,
    "service_a": 35,
    "service_b": 35,
}

node_labels = {
    "client": "Client / UI",
    "api": "API service",
    "background_jobs": "Background jobs",
    "postgres": "Managed Postgres",
    "object_storage": "Object storage",
    "queue": "Queue",
    "worker": "Worker",
    "redis": "Cache / Redis",
    "api_gateway": "API gateway",
    "auth": "Auth service",
    "service_a": "Service A",
    "service_b": "Service B",
}


def build_mermaid(option):
    comps = option.get("components") or []
    lines = ["flowchart TD"]
    prev = None
    for idx, comp in enumerate(comps):
        node = f"N{idx}"
        label = node_labels.get(comp, comp.replace("_", " ").title())
        if comp in {"postgres", "object_storage", "queue", "redis"}:
            lines.append(f"  {node}[(\"{label}\")]")
        else:
            lines.append(f"  {node}[\"{label}\"]")
        if prev is not None:
            lines.append(f"  {prev} --> {node}")
        prev = node
    if not comps:
        lines.append("  X[\"No components provided\"]")
    return "\n".join(lines)


def estimate_cost(option, provider):
    comps = option.get("components") or []
    base = sum(base_component_cost.get(c, 20) for c in comps)
    ops_buffer = 1.15 if len(comps) <= 5 else 1.28
    provider_factor = provider_multiplier[provider]
    monthly_total = round(base * ops_buffer * provider_factor, 2)
    breakdown = []
    for comp in comps:
        line = round(base_component_cost.get(comp, 20) * provider_factor, 2)
        breakdown.append({"component": comp, "monthly_usd": line})
    return monthly_total, breakdown


diagrams = []
cost_estimates = []
for option in ranked:
    diagram = {
        "option_id": option["option_id"],
        "title": option.get("name"),
        "mermaid": build_mermaid(option),
    }
    diagrams.append(diagram)

    for provider in provider_multiplier:
        total, breakdown = estimate_cost(option, provider)
        estimate_id = f"{request_id}:{option['option_id']}:{provider}"
        record = {
            "estimate_id": estimate_id,
            "request_id": request_id,
            "session_id": session_id,
            "option_id": option["option_id"],
            "cloud_provider": provider,
            "monthly_total_usd": total,
            "breakdown": breakdown,
            "assumptions": [
                "Pricing is approximate and should be revalidated against the target region.",
                "Estimates assume a modest production footprint rather than a fully HA enterprise rollout.",
                "Provider multipliers are rough normalization factors, not market quotes.",
            ],
            "confidence": "rough",
            "updated_at": now,
        }
        cost_estimates.append(record)

payload = {
    "request_id": request_id,
    "session_id": session_id,
    "status": "ok",
    "recommended_option_id": raw.get("recommended_option_id"),
    "diagrams": diagrams,
    "cost_estimates": cost_estimates,
    "notes": [
        "Costs are directional only and intentionally labeled rough.",
        "Mermaid diagrams stay at system-flow level so they are easy to review quickly.",
    ],
    "updated_at": now,
}

output_path.write_text(json.dumps(payload, indent=2, sort_keys=True))

writer = Path(os.environ["PROJECT_ROOT"]) / "scripts" / "data_writer.py"
for estimate in cost_estimates:
    subprocess.run([
        "python3",
        str(writer),
        "write",
        "--table",
        "result_cost_estimates",
        "--conflict",
        "estimate_id",
        "--run-id",
        os.environ["RUN_ID"],
        "--records",
        json.dumps(estimate),
    ], check=True)
PY

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: diagram-cost complete"
