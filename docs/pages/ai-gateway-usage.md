<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-AI-GATEWAY-USAGE)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Unity Gateway usage records

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** The system.ai_gateway.usage table: one row per Unity Gateway request, the only data source for Lakelink Mobile token KPIs.
**Synonyms:** system.ai_gateway.usage; gateway logs; usage tracking table

## Definition

Unity Gateway usage records are the `system.ai_gateway.usage` system table, which records each request to Unity Gateway model, model provider and MCP services with requester, service, status, token usage and latency. Spend is recorded separately in `system.billing.usage` (DBUs).

## Business use

The single real data source for every Lakelink Mobile tokenomics KPI; no synthetic history is used (CEO directive #10). MEASURED, this workspace, system.ai_gateway.usage, last 30 days as of 2026-12-04 (decision D-SCALE-CLAIMS): 609,814 requests and 8.77B tokens.

## How it is measured

Read through the masked usage view (task S1-USAGE-VIEWS) that feeds the four tokenomics metric views (all planned): `cdm_tmforum.tokenomics.tokenomics_spend_metrics`, `cdm_tmforum.tokenomics.tokenomics_routing_metrics`, `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` and `cdm_tmforum.tokenomics.tokenomics_governance_metrics`.

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/
* https://docs.databricks.com/aws/en/ai-gateway/cost-observability/
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* system.ai_gateway.usage
* system.billing.usage
* Masked usage view (task S1-USAGE-VIEWS, planned)
