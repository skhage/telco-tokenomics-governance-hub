<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-AI-TOKENOMICS)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# AI tokenomics

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Measuring and managing the tokens Lakelink Mobile's AI workloads consume, what they cost, and the value they return.
**Synonyms:** AI FinOps; token economics; LLM cost management

## Definition

AI tokenomics is the practice of measuring and managing what AI workloads consume in tokens and what that consumption costs, and relating token usage to the value each use case creates. It applies FinOps unit economics, such as cost per token and cost per inference, to model usage.

## Business use

Lakelink Mobile uses AI tokenomics to find waste in real Unity Gateway traffic, steer work to right-sized models and show spend by team and use case. It is the umbrella concept for the three hub pillars: waste found, empowerment and governance.

## How it is measured

Token, request and spend KPIs in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` (planned, task S1-DOC-MV-SPEND). Spend is list-price cost from `system.billing.usage` joined to `system.billing.list_prices`; tokens come from `system.ai_gateway.usage`.

## Links to add when the Page is created

**SOURCE**
* https://www.finops.org/framework/technology-categories/ai/
* https://www.finops.org/wg/finops-for-ai-overview/
* Project plan: resources/project_plan.md

**RELATED_ASSETS**
* system.ai_gateway.usage
* system.billing.usage
* system.billing.list_prices
* cdm_tmforum.tokenomics.tokenomics_spend_metrics (planned)
* Page: Lakelink Mobile AI Tokenomics and Model Governance Hub
