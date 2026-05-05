#!/usr/bin/env bash
# Check required environment variables are set.
set -euo pipefail

missing=0
if [ -z "${PG_CONNECTION_STRING:-}" ]; then echo "MISSING: PG_CONNECTION_STRING"; missing=$((missing+1)); fi
if [ -z "${ORG_ID:-}" ]; then echo "MISSING: ORG_ID"; missing=$((missing+1)); fi
if [ -z "${AGENT_ID:-}" ]; then echo "MISSING: AGENT_ID"; missing=$((missing+1)); fi
if [ -z "${RUN_ID:-}" ]; then echo "MISSING: RUN_ID"; missing=$((missing+1)); fi
if [ -z "${GITHUB_TOKEN:-}" ]; then echo "MISSING: GITHUB_TOKEN"; missing=$((missing+1)); fi
if [ -z "${CLOUD_API_TOKEN:-}" ]; then echo "MISSING: CLOUD_API_TOKEN"; missing=$((missing+1)); fi
if [ -z "${NOTION_TOKEN:-}" ]; then echo "MISSING: NOTION_TOKEN"; missing=$((missing+1)); fi
if [ -z "${WEB_APP_DEMO:-}" ]; then echo "MISSING: WEB_APP_DEMO"; missing=$((missing+1)); fi

if [ $missing -gt 0 ]; then
    echo "$missing required env var(s) missing"
    exit 1
fi
echo "OK: all required env vars set"
