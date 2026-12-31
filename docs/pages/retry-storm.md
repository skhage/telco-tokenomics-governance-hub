# Retry storm

* Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b), label-only exception per D-DOMAIN
* Page: pages/90918551-1879-4063-b038-82ca243b2f98 (DRAFT, created 2026-12-22 by @doc-sme, X1-DOC-KPI-AGENT-RUN-DEF)
* Description: A Lakelink Mobile agent run whose gateway retries pile up past the retry ceiling, multiplying token cost for the same task.
* Synonyms: retry loop, retry burst, retry-storm run
* Sources: AI FinOps Overview, FinOps Foundation: https://www.finops.org/wg/finops-for-ai-overview/; resources/scope_expansion_agentic_enterprise.md (X1)
* Related assets: cdm_tmforum.tokenomics.tokenomics_agent_run_v; cdm_tmforum.tokenomics.tokenomics_agent_run_metrics (created 2026-12-23, X1-DOC-MV-AGENT-RUN); KPI-ERROR-RETRY-RATE; Page Error and retry waste; Page Agent run
* Links added: SOURCE tokenomics_agent_run_v, SOURCE FinOps URL, RELATED_ASSETS page Agent run

## Definition
A retry storm is an agent run in which repeated retry attempts pile up past the Lakelink Mobile retry ceiling. It is a run-level pattern, distinct from the request-level error and retry rate (KPI-ERROR-RETRY-RATE, Page "Error and retry waste").

Policy (decided 2026-12-23, D-AGENT-RUN-THRESHOLDS): a run with 3 or more extra routing attempts (`retry_count` >= 3, from `routing_information.attempts`).

## Business use
FinOps Foundation lists retry-storm alerts as a control for agent loops. Each retry re-sends the prompt, so a storm multiplies token cost without a new outcome.

## How it is measured
Metric view `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics`, measure `retry_storm_rate` = runs with retry_count >= 3 divided by all runs.
W30 (W30 = [2026-11-04, 2026-12-04) UTC, claim label PROXY, measured 2026-12-22): 0 of 493 runs have any gateway retry (`retry_count` = 0 in every run). Client-side retries are not visible as retries on the session proxy; they appear as separate steps. @data-engineer is confirming the retry signal (DOC-DE-RETRY-SIGNAL-20261222). Until then the KPI shows 'signal not yet observed', not 0%, and is not used for a claim.
