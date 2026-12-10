<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-MODEL-TIER)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04 | Revised: 2026-12-10 (S1-DOC-KPI-CLAIM-LABELS, final tier list v1)
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Model tier

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** The cost-and-capability class of a model (frontier, small proprietary, open weight, embedding) used to find where tokens and spend concentrate.
**Synonyms:** tier; model class; frontier model; open-weight model; small proprietary model

## Definition

A model tier is the cost-and-capability class of a model that Lakelink Mobile calls through Unity Gateway. Tiers are assigned by a rule on the destination model name:
* **Frontier:** the largest general models (Claude Opus and Sonnet, GPT-5 and GPT-6 families, Gemini Pro), excluding their small variants.
* **Other proprietary (small):** smaller proprietary models (names containing nano, mini, haiku, flash or lite as a whole word), plus proprietary models not otherwise matched.
* **Open weight:** openly licensed models (Llama, Qwen, gpt-oss, Gemma, Mistral, and the telco-tuned openjev model).
* **Embedding:** embedding models (GTE, BGE, any name containing embedding).
* **Unknown:** the gateway recorded no model (mostly failed requests or MCP tool calls).

The telco-specialized and conventional ML tiers in the project plan map to Lakelink Mobile model services (lakelink-telco, lakelink-classifier) and are reported through those services, not through this name rule.

## Business use

Tiering shows how much traffic and token volume sits on frontier models and which work could move to a cheaper tier. MEASURED W30: Nov 4 - Dec 3, 2026 (UTC); model requests, excl. MCP tool calls (decision D-SCALE-CLAIMS, amended 2026-12-07): frontier models were 10.57% of model requests (56,205 / 531,666) but 72.5% of tokens (6.36B / 8.77B). The story is token concentration, not request share. Under the final tier list (moving gpt-5-nano and gpt-5-4-mini out of frontier) the request share becomes 10.56% and the token share stays 72.5%; booth surfaces switch only after @pm amends D-SCALE-CLAIMS.

## How it is measured

Dimension `model_tier` and measures `frontier_share_model_requests`, `frontier_share_tokens` and `frontier_share_spend` in the metric view `cdm_tmforum.tokenomics.tokenomics_spend_metrics`, filtered to `in_booth_window_w30`. The same tier rule feeds `cdm_tmforum.tokenomics.tokenomics_routing_metrics`.

## Links to add when the Page is created

**SOURCE**
* Project plan: resources/project_plan.md
* Decision D-SCALE-CLAIMS (amended 2026-12-07)
* Decision D-BOOTH-WINDOW
* Databricks docs: AI Gateway usage system table (system.ai_gateway.usage)

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_spend_metrics
* cdm_tmforum.tokenomics.tokenomics_routing_metrics
* Model services lakelink-frontier, lakelink-open, lakelink-telco, lakelink-classifier
