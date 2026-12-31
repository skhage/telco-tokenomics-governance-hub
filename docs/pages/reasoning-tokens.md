# Reasoning tokens

* Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b), label-only exception per D-DOMAIN
* Page: pages/fc63a9fb-3f6a-4896-b7ce-c2aa7cf9da49 (DRAFT, created 2026-12-22 by @doc-sme, X1-DOC-KPI-AGENT-RUN-DEF)
* Description: Output tokens a model spends on internal reasoning before answering; billed like output tokens and reported only by some providers.
* Synonyms: thinking tokens, reasoning token share, output reasoning tokens
* Sources: resources/scope_expansion_agentic_enterprise.md (X1); system.ai_gateway.usage column output_reasoning_tokens
* Related assets: cdm_tmforum.tokenomics.tokenomics_agent_run_v; cdm_tmforum.tokenomics.tokenomics_agent_run_metrics (planned); Page Agent run
* Links added: SOURCE tokenomics_agent_run_v, RELATED_ASSETS page Agent run

## Definition
Reasoning tokens are output tokens a model generates for internal reasoning before its visible answer. Unity Gateway reports them as `output_reasoning_tokens` only when the provider returns them; when none are reported the value is NULL, never 0.

## Business use
Reasoning-token share shows how much of Lakelink Mobile output spend goes to thinking rather than answers, which informs routing simple tasks to non-reasoning models.

## How it is measured
Metric view `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics`, measure `reasoning_token_share` = sum(reasoning_tokens) / sum(output_tokens), computed **only over runs where the provider reports reasoning tokens** (reasoning_tokens IS NOT NULL), and shown with the count of reporting runs.
W30 (W30 = [2026-11-04, 2026-12-04) UTC, claim label PROXY, measured 2026-12-22): 15 of 493 runs report reasoning tokens; in those runs 34,852 of 163,056 output tokens (21.4%) are reasoning tokens. Do not present 21.4% as a share of all output tokens (39,848,666 W30 output tokens).
