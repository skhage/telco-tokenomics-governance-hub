<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-OVERSIZED-CONTEXT)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Oversized context

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A request that sends far more input tokens than the task needs, raising cost per request without better answers.
**Synonyms:** context bloat; prompt bloat; long-context waste; tokens per request outlier

## Definition

Oversized context is a request that sends far more input tokens than the task needs, for example whole documents or long conversation history, so cost per request rises without better answers.

## Business use

A main waste signal in real traffic: a model with few requests can still consume the most tokens. MEASURED, this workspace, system.ai_gateway.usage, last 30 days as of 2026-12-04 (decision D-SCALE-CLAIMS): claude-opus-5-5 averaged about 291.6K tokens per request versus about 877 for Llama 3.3 70B.

## How it is measured

Tokens per request and oversized-context request share in `cdm_tmforum.tokenomics.tokenomics_routing_metrics` (planned); thresholds come from task S1-WASTE-SIGNALS.

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/
* Decision D-SCOPE-REAL-USAGE
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_routing_metrics (planned)
* system.ai_gateway.usage
