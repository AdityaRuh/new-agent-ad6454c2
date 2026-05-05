---
name: architecture-generate
version: 1.0.0
description: "Produce 2-3 realistic system design options grounded in the normalized request and source context."
user-invocable: true
metadata:
  openclaw:
    requires:
      bins: [bash, python3]
      env: [PG_CONNECTION_STRING, ORG_ID, AGENT_ID, RUN_ID]
    primaryEnv: PG_CONNECTION_STRING
---
# Architecture Generate

## I/O Contract

- **Input:** `/tmp/intake-clarify_${RUN_ID}.json`
- **Output:** `/tmp/architecture-generate_${RUN_ID}.json`

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
