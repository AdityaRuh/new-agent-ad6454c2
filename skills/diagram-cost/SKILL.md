---
name: diagram-cost
version: 1.0.0
description: Render Mermaid diagrams and rough monthly cost estimates for each shortlisted architecture.
user-invocable: true
metadata:
  openclaw:
    requires:
      bins: [bash, python3]
      env: [PG_CONNECTION_STRING, ORG_ID, AGENT_ID, RUN_ID, CLOUD_API_TOKEN]
    primaryEnv: PG_CONNECTION_STRING
---
# Diagram Cost

## I/O Contract

- **Input:** `/tmp/tradeoff-optimize_${RUN_ID}.json`
- **Output:** `/tmp/diagram-cost_${RUN_ID}.json`

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
