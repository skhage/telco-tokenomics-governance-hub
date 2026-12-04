<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-MODEL-TIER)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Model tier

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** The cost-and-capability class of a model (frontier, open weight, telco specialized, conventional ML) used to find tier waste.
**Synonyms:** frontier model; open-weight model; telco-specialized model; conventional ML; model class

## Definition

A model tier is the cost-and-capability class of a model in Lakelink Mobile's catalog: frontier (largest, most expensive general models), open weight (openly licensed models such as Llama), telco specialized (small models tuned or prompted for telco tasks) and conventional ML (classic classifiers).

## Business use

Tiering shows how much traffic and token volume sits on frontier models and which work could move to a cheaper tier. MEASURED, this workspace, system.ai_gateway.usage, last 30 days as of 2026-12-04 (decision D-SCALE-CLAIMS): frontier-class models were 9.2% of requests but 72.5% of tokens, so the story is token concentration, not request share. The frontier tier list (currently matched by name: opus, sonnet, gpt-5, gpt-6, gemini-pro) is provisional until the model-tier KPI definition is fixed in task S1-DOC-KPI-CLAIM-LABELS.

## How it is measured

Frontier share of requests, tokens and spend by tier dimension in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* Project plan: resources/project_plan.md
* Decision D-FRONTIER-FALLBACK
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_spend_metrics (planned)
* Model services lakelink-frontier, lakelink-open, lakelink-telco, lakelink-classifier
