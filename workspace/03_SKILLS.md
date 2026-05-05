# Step 3 of 5 — Skills

## Added Skills

| #    | Skill ID                  | Skill Name               | Mode   | Risk Level | Description                |
|------|---------------------------|--------------------------|--------|------------|----------------------------|
| S1   | `data-writer` | Data Writer | Auto | Low | Provision, write, and query the agent database schema via scripts/data_writer.py. Use for all PostgreSQL operations and any result-table persistence. |
| S2   | `result-query` | Result Query | Auto | Low | Read stored records from the agent result tables for inspection and follow-up questions. |
| S3   | `github-action` | GitHub Action | Auto | Low | Git branch + PR workflow for syncing agent changes to GitHub. Creates feature branches, commits changes, and opens pull requests against main. NEVER pushes to main directly. MANDATORY for every agent. |
| S4   | `intake-clarify` | Intake Clarify | Auto | Low | Normalize a design request, identify missing constraints, and return the smallest useful clarification set. |
| S5   | `architecture-generate` | Architecture Generate | Auto | Low | Produce 2-3 realistic system design options grounded in the normalized request and source context. |
| S6   | `tradeoff-optimize` | Tradeoff Optimize | Auto | Low | Rank architecture options, explain the tradeoffs, and choose the best-fit default for the current constraints. |
| S7   | `diagram-cost` | Diagram Cost | Auto | Low | Render Mermaid diagrams and rough monthly cost estimates for each shortlisted architecture. |

## Skill Dependencies (Execution Order)

```
data-writer
result-query
github-action
intake-clarify
architecture-generate ← depends on intake-clarify
tradeoff-optimize ← depends on architecture-generate
diagram-cost ← depends on tradeoff-optimize
```

## Execution Mode Summary

| Mode  | Count          |
|-------|----------------|
| HiTL  | 0              |
| Auto  | 7 |
