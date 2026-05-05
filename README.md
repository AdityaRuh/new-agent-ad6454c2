# 🏗️ AutoSys Architect

AI system design and optimization agent that turns product ideas, repo context, and changing constraints into realistic architecture options, tradeoff analysis, diagrams, and rough cost estimates.

## Quick Start

```bash
git clone git@github.com:${GITHUB_OWNER}/autosys-architect.git
cd autosys-architect

# 1. Configure
cp .env.example .env
# Edit .env with your credentials (see "Required Environment Variables" below)

# 2. One-shot setup: validates env, installs deps, provisions DB, registers cron
chmod +x setup.sh
./setup.sh
```

## Manual Setup (if you prefer step-by-step)

```bash
cp .env.example .env             # then edit it
set -a; source .env; set +a       # load vars into the current shell
bash check-environment.sh         # verify everything required is set
bash install-dependencies.sh      # pip install psycopg2-binary, pyyaml
python3 scripts/data_writer.py provision   # create tables in your schema
openclaw cron add --file cron/weekly-optimization.json
```

## Running

```bash
bash test-workflow.sh             # run every skill in order locally (smoke test)
openclaw cron run --name weekly-optimization    # trigger manually
openclaw cron list                # see registered jobs
openclaw cron runs                # see run history
```

## Required Environment Variables

| Variable | Description |
|----------|-------------|
| `PG_CONNECTION_STRING` | PostgreSQL connection string |
| `ORG_ID` | Organization identifier |
| `AGENT_ID` | Agent identifier |
| `RUN_ID` | Run identifier |
| `GITHUB_TOKEN` | GitHub token |
| `CLOUD_API_TOKEN` | Cloud provider API token |
| `NOTION_TOKEN` | Docs/Notion token |
| `WEB_APP_DEMO` | Web app demo |

## Skills

| Skill | Mode | Description |
|-------|------|-------------|
| `data-writer` | Auto | Provision, write, and query the agent database schema via scripts/data_writer.py. Use for all PostgreSQL operations and any result-table persistence. |
| `result-query` | User-invocable | Read stored records from the agent result tables for inspection and follow-up questions. |
| `github-action` | User-invocable | Git branch + PR workflow for syncing agent changes to GitHub. Creates feature branches, commits changes, and opens pull requests against main. NEVER pushes to main directly. MANDATORY for every agent. |
| `intake-clarify` | User-invocable | Normalize a design request, identify missing constraints, and return the smallest useful clarification set. |
| `architecture-generate` | User-invocable | Produce 2-3 realistic system design options grounded in the normalized request and source context. |
| `tradeoff-optimize` | User-invocable | Rank architecture options, explain the tradeoffs, and choose the best-fit default for the current constraints. |
| `diagram-cost` | User-invocable | Render Mermaid diagrams and rough monthly cost estimates for each shortlisted architecture. |

## Scheduled Jobs

| Job Name | Schedule | Notes |
|----------|----------|-------|
| `weekly-optimization` | `0 9 * * 1` | Timezone: UTC |


## Architecture

- **Runtime**: OpenClaw AI agent framework
- **Data Layer**: PostgreSQL via `scripts/data_writer.py`
- **Scheduling**: OpenClaw cron
- **Schema**: `org_{org_id}_a_autosys_architect`

## Directory Structure

```
autosys-architect/
├── README.md
├── openclaw.json
├── result-schema.yml
├── env-manifest.yml
├── .env.example
├── requirements.txt
├── .gitignore
├── check-environment.sh
├── install-dependencies.sh
├── test-workflow.sh
├── cron/
├── workflows/
├── scripts/
│   ├── data_writer.py
│   └── github_action.py
├── skills/
└── workspace/
    ├── SOUL.md
    ├── 01_IDENTITY.md
    ├── 02_RULES.md
    ├── 03_SKILLS.md
    ├── 04_TRIGGERS.md
    ├── 05_ACCESS.md
    ├── 06_WORKFLOW.md
    └── 07_REVIEW.md
```
