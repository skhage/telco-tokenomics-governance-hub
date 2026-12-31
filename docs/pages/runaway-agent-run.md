# Runaway agent run

* Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b), label-only exception per D-DOMAIN
* Page: pages/3acb8145-810f-420c-ba1b-1243647620a9 (DRAFT, created 2026-12-22 by @doc-sme, X1-DOC-KPI-AGENT-RUN-DEF)
* Description: A Lakelink Mobile agent run that exceeds the step or token ceiling, a sign of an uncontrolled loop burning tokens without value.
* Synonyms: runaway agent, runaway run, agent loop, uncontrolled agent
* Sources: Agentic AI Governance Requires More Than Policies, Gartner: https://www.gartner.com/en/articles/agentic-ai-infrastructure-governance; AI FinOps Overview, FinOps Foundation: https://www.finops.org/wg/finops-for-ai-overview/; resources/scope_expansion_agentic_enterprise.md (X1)
* Related assets: cdm_tmforum.tokenomics.tokenomics_agent_run_v; cdm_tmforum.tokenomics.tokenomics_agent_run_metrics (created 2026-12-23, X1-DOC-MV-AGENT-RUN); Page Agent run
* Links added: SOURCE tokenomics_agent_run_v, SOURCE Gartner URL, SOURCE FinOps URL, RELATED_ASSETS page Agent run

## Definition
A runaway agent run is an agent run that goes over the Lakelink Mobile step ceiling **or** token ceiling: more than N steps or more than M total tokens in one run. Gartner names excessive token consumption and uncontrolled resource usage as agentic failure modes.

Policy (decided 2026-12-23, D-AGENT-RUN-THRESHOLDS): N = 240 steps and M = 83,000,000 total tokens, the W30 95th percentiles (240.2 steps, 83,001,735.6 tokens) rounded down and frozen. The ceilings do not re-compute per window. Runaway is a behaviour (loop) concept, not a dollar ceiling, because cost per run depends on which model the run used.

## Business use
* Finds agents that loop, so owners can add a max-steps cap or a per-agent token ceiling (FinOps Foundation controls for agent loops).
* Unity Gateway rate limits per principal or service act as the circuit breaker.

## How it is measured
Metric view `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics`, measure `runaway_run_rate` = runs with step_count > N or total_tokens > M, divided by all runs. Thresholds live in the metric view, not in `tokenomics_agent_run_v`.
W30 (W30 = [2026-11-04, 2026-12-04) UTC, claim label PROXY, measured 2026-12-23 with MEASURE() on the metric view): 29 of 493 runs (5.9%) exceed the frozen ceilings. Because the ceiling is the W30 p95, the W30 rate is about 5% by construction: it is a monitoring rate for LIVE against the frozen W30 baseline, NOT a waste KPI.
Measure `runaway_cost_share` = list $ in runaway runs / all agent-run list $. W30: 1,381.27 / 2,752.81 USD = 50.2% (PROXY, SUBSET OF TOKEN SPEND). Read it as cost concentration in the longest runs. No savings or avoidable-cost figure is derived from it (D-AGENT-RUN-THRESHOLDS 4).
