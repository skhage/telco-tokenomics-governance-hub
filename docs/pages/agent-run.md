# Agent run

* Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b), label-only exception per D-DOMAIN
* Page: pages/8088e308-23c3-4d8e-974d-1236db1c1a20 (DRAFT, created 2026-12-22 by @doc-sme, X1-DOC-KPI-AGENT-RUN-DEF)
* Description: One end-to-end task by a Lakelink Mobile AI agent: every model call and tool call it makes, counted, costed and governed as one unit.
* Synonyms: agent task, agent session, run, agent run (session proxy)
* Sources: AI FinOps Overview, FinOps Foundation: https://www.finops.org/wg/finops-for-ai-overview/; How to measure agentic AI ROI, McKinsey: https://www.mckinsey.com/capabilities/quantumblack/our-insights/cost-versus-value-managing-agentic-ai-system-performance; resources/scope_expansion_agentic_enterprise.md (X1)
* Related assets: cdm_tmforum.tokenomics.tokenomics_agent_run_v; cdm_tmforum.tokenomics.tokenomics_agent_run_metrics (planned); system.ai_gateway.usage; Pages Runaway agent run, Retry storm, Reasoning tokens
* Links added: SOURCE tokenomics_agent_run_v, SOURCE FinOps URL, SOURCE McKinsey URL, RELATED_ASSETS pages Runaway agent run, Retry storm, Reasoning tokens

## Definition
An agent run is one end-to-end task performed by a Lakelink Mobile AI agent, including every model call, tool call and retry it makes until it stops. Cost per request hides cost per task, so the hub measures agents per run.

Until the unified OpenTelemetry trace table exists (X-HUMAN-TRACE-TABLE), a run is a **session proxy**: all `system.ai_gateway.usage` rows that share one `session_metadata.client_session_id` (plus `client_subagent_id`). One usage row counts as one step. Every number on this proxy carries the **PROXY** claim label.

## Business use
* FinOps Foundation recommends cost per inference, per user and per successful outcome, reported as distributions, and lists per-agent token ceilings, retry-storm alerts and max-steps caps as controls for agent loops.
* Lakelink Mobile uses the run as the unit for the Waste pillar: cost per run (p50/p90), steps per run, runaway runs, retry storms and cost per successful run.

## How it is measured
Metric view `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics` (planned, X1-DOC-MV-AGENT-RUN) over `cdm_tmforum.tokenomics.tokenomics_agent_run_v`. Measures: runs, cost per run p50/p90 (list-price USD, SUBSET OF TOKEN SPEND), steps per run p50/p90, tool calls per run (NULL on the session proxy), runaway-run rate, retry-storm rate, reasoning-token share, cost per successful run.

W30 (W30 = [2026-11-04, 2026-12-04) UTC, claim label PROXY (session proxy, not trace), measured 2026-12-22 from tokenomics_agent_run_v): 493 runs; 2,752.81 USD list cost; cost per run p50 1.11 USD, p90 11.10 USD; steps per run p50 58, p90 156.8.
Never sum W30 and LIVE runs (D-MV-W30-ONLY). Run cost is not additive to Foundation Model spend; it is already inside it.
