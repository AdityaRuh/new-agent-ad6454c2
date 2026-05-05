---
name: tradeoff-optimize
version: 1.0.0
description: "Rank architecture options, explain the tradeoffs, and choose the best-fit default for the current constraints."
user-invocable: true
metadata:
  openclaw:
    requires:
      bins: [bash, python3]
      env: [PG_CONNECTION_STRING, ORG_ID, AGENT_ID, RUN_ID]
    primaryEnv: PG_CONNECTION_STRING
---
# Tradeoff Optimize

## I/O Contract

- **Input:** `/tmp/architecture-generate_${RUN_ID}.json`
- **Output:** `/tmp/tradeoff-optimize_${RUN_ID}.json`

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
