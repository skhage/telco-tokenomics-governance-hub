<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-PROMPT-CACHE-REUSE)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Prompt cache reuse

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** The share of input tokens served from a provider's prompt cache instead of being processed fresh.
**Synonyms:** prompt caching; cached input tokens; cache hit rate; cache_read_input_tokens; cache-read share

## Definition

Prompt cache reuse is the share of input tokens served from a provider's prompt cache (cache-read input tokens) instead of being processed fresh. Providers price cached input at a discount to uncached input.

## Business use

Higher cache reuse lowers cost for repeated prompt prefixes; low reuse is a waste signal. MEASURED, this workspace, system.ai_gateway.usage, last 30 days as of 2026-12-04 (decision D-SCALE-CLAIMS): 95.4% of input tokens were cache reads. Billing records DBUs per endpoint-hour, not per token type, so the KPI is token-based, not cost-based (CFO-Q-20261203-1).

## How it is measured

Cache reuse ratio = cache-read input tokens / input tokens, in `cdm_tmforum.tokenomics.tokenomics_routing_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* https://developers.openai.com/api/docs/guides/prompt-caching
* https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/api-reference
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_routing_metrics (planned)
* system.ai_gateway.usage
