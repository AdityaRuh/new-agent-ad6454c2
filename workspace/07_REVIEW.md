# Review — Final Summary Before Deployment

## Agent Card

| Field              | Value                          |
|--------------------|--------------------------------|
| **Name**           | 🏗️ AutoSys Architect |
| **ID**             | `autosys-architect`           |
| **Version**        | 1.0.0 |
| **Scope**          | AI system design and optimization agent that turns product ideas, repo context, and changing constraints into realistic architecture options, tradeoff analysis, diagrams, and rough cost estimates.      |
| **Tone**           | Expert, pragmatic, transparent, collaborative             |
| **Model**          | Claude Sonnet 4 (primary), Claude Haiku (fallback) |
| **Token Budget**   | 2000000 tokens/month |

## Skills Summary

| Skill                     | Mode         |
|---------------------------|--------------|
| Data Writer | 🟢 Auto |
| Result Query | 🟢 Auto |
| GitHub Action | 🟢 Auto |
| Intake Clarify | 🟢 Auto |
| Architecture Generate | 🟢 Auto |
| Tradeoff Optimize | 🟢 Auto |
| Diagram Cost | 🟢 Auto |

## Post-Deployment Checklist

- [ ] Verify required secrets exist for GitHub, cloud pricing, and Notion connectors
- [ ] Confirm weekly cron is enabled at 0 9 * * 1 UTC
- [ ] Run a sample architecture request end-to-end
- [ ] Validate Mermaid rendering in the web demo
- [ ] Check that cost estimates are labeled rough and assumption-based
- [ ] Test GitHub PR comment output in a dry run
- [ ] Review the first scheduled optimization pass for false positives
