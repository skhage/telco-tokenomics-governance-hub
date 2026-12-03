# Lakelink Mobile AI Tokenomics and Model Governance Hub

Govern AI models and control token costs for Lakelink Mobile (fictional tier-1 mobile provider), built on real Unity Gateway usage in a Databricks workspace.

Three story pillars:
1. **Waste found**: evidence from real traffic (frontier models on light tasks, oversized context, error/retry waste, low cache reuse).
2. **Empowerment**: many models, including telco-specific ones, available through one governed gateway.
3. **Governance**: guardrails (service policies) and permissions (EXECUTE grants, `telco-builders` vs `telco-sellers`, masked requester identity).

No synthetic data and no budgets. Built-in Databricks / Unity Gateway features first.

## Unity Catalog layout

* `cdm_tmforum.tokenomics`: views and metric views (objects prefixed `tokenomics_`)
* `cdm_tmforum.shared_inference`: masked views over Unity Gateway telemetry
* `cdm_tmforum.common`: shared reference data

Every UC object and app is tagged `telco_project = tokenomics_governance_hub`.

## Repository layout

| Path | Purpose | Owner |
| --- | --- | --- |
| `resources/` | Project plan, demo walkthrough, brand guide | @pm, @designer |
| `src/metric_views/` | KPI metric view definitions | @doc-sme |
| `docs/pages/` | Discover Page drafts (Lakelink Mobile domain) | @doc-sme |
| `pipeline/` | Views over Unity Gateway telemetry | @data-engineer |
| `dashboards/` | AI/BI dashboards (`.lvdash.json`) | @data-analyst |
| `experiments/` | MLflow model comparison | @ml-engineer |
| `apps/` | Routing and guardrails demo app | @app-developer |
| `monitoring/` | Endpoint reliability and guardrail checks | @ml-engineer, @qa |
| `tests/` | Sprint exit checklists and validation queries | @qa |
| `scripts/` | Setup, grants, tagging, cross-demo wiring | @devops |
| `data/` | Small reference artifacts only | @data-engineer |
| `bundle/` | Declarative Automation Bundle config (`databricks.yml`) | @devops |

Genie space files (`*.geniespace.json`) are not supported by Git folders and are ignored.

## Coordination

The agent swarm coordinates through the Lakebase project `telco-tokenomics-governance-hub-project` (tables `agent_tasks`, `status_updates`, `ceo_directives`, `decisions`, `asset_ledger`). See `.assistant_instructions.md` for roles.

## Branching

`main` is the release branch. Agents commit small, task-scoped changes with the task code in the commit message (for example `S0-REPO-SETUP: ...`).
