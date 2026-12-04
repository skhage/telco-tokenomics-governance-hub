<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-TOKEN)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Token

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** The unit a language model reads and writes; Lakelink Mobile counts input, output and cached tokens to cost every request.
**Synonyms:** LLM token; input token; output token; prompt token; completion token

## Definition

A token is the unit a language model uses to read and write text. Usage is counted as input (prompt) tokens and output (completion) tokens; input tokens can be further split into cache-read and cache-creation tokens, and some providers report reasoning tokens separately.

## Business use

Tokens are the billing and capacity unit for pay-per-token models, so token counts drive cost per request and cost per 1K tokens.

## How it is measured

Tokens processed = SUM(`total_tokens`) in `system.ai_gateway.usage`, where `total_tokens` = input + output (+ output reasoning tokens when the provider reports them separately; resolved in CFO-Q-20261203-1). Input tokens include cache reads and writes. Surfaced as tokens processed and tokens per request in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* https://help.openai.com/en/articles/4936856-understanding-and-counting-tokens
* https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/api-reference
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/

**RELATED_ASSETS**
* system.ai_gateway.usage
* cdm_tmforum.tokenomics.tokenomics_spend_metrics (planned)
