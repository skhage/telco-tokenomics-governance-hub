<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-GATEWAY-ROUTE)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# AI Gateway route (default vs optimized)

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A model service's routing setup: default sends all traffic to frontier; optimized sends each task to the cheapest fit model.
**Synonyms:** default route; optimized route; traffic split; fallback; model routing

## Definition

An AI Gateway route is the routing configuration of a model service. The default route sends all traffic to the frontier model (the before state); the optimized route sends each task type to the cheapest model that fits it. In Unity Gateway this is built with the model service's traffic split and fallbacks (decision D-BUILTIN-FIRST).

## Business use

Comparing default and optimized routing quantifies the savings from right-sizing models, the core waste story of the demo. Any annualized savings figure must show its method (30-day measured x 365/30, decision D-SCALE-CLAIMS).

## How it is measured

Savings if routed to a cheaper model in `cdm_tmforum.tokenomics.tokenomics_routing_metrics` (planned, task S1-DOC-MV-ROUTING).

## Links to add when the Page is created

**SOURCE**
* Project plan: resources/project_plan.md
* https://docs.databricks.com/aws/en/ai-gateway/index/
* Decision D-BUILTIN-FIRST
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_routing_metrics (planned)
* App lakelink-mobile-ai-hub, Routing tab (planned)
