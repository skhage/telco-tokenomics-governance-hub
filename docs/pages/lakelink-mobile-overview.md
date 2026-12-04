<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-LAKELINK-MOBILE-OVERVIEW)
Owner role: @doc-sme | Task: S0-DOC-DOMAIN | Drafted: 2026-12-03
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN: account tag-policy limit reached).
Create as DRAFT once the domain exists. Do not place under Lakelink Fiber (branding rule, directive #1).
-->

# Lakelink Mobile AI Tokenomics and Model Governance Hub

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Lakelink Mobile's hub for AI token cost, model choice and governance, built on real Unity Gateway usage.
**Synonyms:** AI Tokenomics Hub; AI FinOps Hub; Model Governance Hub; Lakelink AI FinOps; Tokenomics and Model Governance Hub

## Definition

The Lakelink Mobile AI Tokenomics and Model Governance Hub is the Lakelink Mobile business area that covers how the company's AI workloads consume tokens, which models serve them, what that usage costs, and how model access is governed. Lakelink Mobile is a fictional tier-1 mobile provider used for this demo. The hub reads real Unity Gateway telemetry (`system.ai_gateway.usage`, per-service inference tables and the trace table) and real list prices (`system.billing.list_prices`); it uses no synthetic data and no budgets.

The hub tells one story: developers tend to default to the most expensive (frontier) model, and the platform finds the waste, fixes the routing and governs the whole stack.

## Business use

Pages and KPIs in this domain are organized by three pillars:

* **Waste found** -- evidence from real traffic: frontier models used for light tasks, oversized context per request, error and retry waste, and low cache reuse.
* **Empowerment** -- more projects unlocked because many models, including telco-specific ones, are available through one governed gateway.
* **Governance** -- guardrails (service policies such as PII masking and content filtering) and permissions (EXECUTE grants on model services, the `telco-builders` and `telco-sellers` groups, and masked requester identity).

The domain is the shared vocabulary for the Lakelink Mobile AI FinOps dashboard, its embedded Genie agent, the routing demo app, the guardrails demo and the model comparison experiment. Dashboards and Genie spaces consume the governed metric views defined here instead of redefining KPIs.

## How it is measured

KPIs are Unity Catalog metric views in `cdm_tmforum.tokenomics` (decision D-CATALOG):

* `cdm_tmforum.tokenomics.tokenomics_spend_metrics` -- tokens processed, tokens per request, cost per 1K tokens, total AI spend, frontier share (planned, task S1-DOC-MV-SPEND).
* `cdm_tmforum.tokenomics.tokenomics_routing_metrics` -- waste and routing opportunity: oversized-context requests, frontier-on-light-task share, error/retry waste, cache reuse, savings if routed to a cheaper model (planned, task S1-DOC-MV-ROUTING).
* `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` -- accuracy, latency p50/p99, error rate, cost per task (planned, task S1-DOC-MV-QUALITY).
* `cdm_tmforum.tokenomics.tokenomics_governance_metrics` -- policy violation rate (planned, task S3-DOC-MV-GOVERNANCE).

All KPIs read a masked usage view over `system.ai_gateway.usage` (task S1-USAGE-VIEWS) so requester identity and other-customer endpoint names are never shown.

## Links to add when the Page is created

**SOURCE**
* Project plan: `/Users/stephen.hage@databricks.com/telco-tokenomics-governance-hub/resources/project_plan.md`
* Databricks docs: AI Gateway usage tracking system table (`system.ai_gateway.usage`) -- https://docs.databricks.com/aws/en/ai-gateway/
* Databricks docs: billable usage and pricing system tables -- https://docs.databricks.com/aws/en/admin/system-tables/billing

**RELATED_ASSETS**
* Schema `cdm_tmforum.tokenomics`
* Schema `cdm_tmforum.shared_inference`
* Schema `cdm_tmforum.common`
* Metric views above, once created
* Dashboard and Genie space from tasks S2-DASHBOARD and S2-GENIE, once created
