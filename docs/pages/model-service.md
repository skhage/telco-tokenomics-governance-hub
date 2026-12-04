<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-MODEL-SERVICE)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Model service

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A Unity Gateway securable giving apps one stable model name, with routing, fallbacks, rate limits and policies behind it.
**Synonyms:** Unity Gateway model service; AI Gateway endpoint; serving endpoint

## Definition

A model service is a Unity Catalog securable in Unity Gateway that gives applications one stable name for a model, with destinations, fallbacks, rate limits and service policies configured behind it. Models or fallbacks can change without changing the name the application calls.

## Business use

Lakelink Mobile exposes frontier, open, telco and classifier models as model services so every call is governed, logged and costed in one place. MEASURED, this workspace, system.ai_gateway.usage, last 30 days as of 2026-12-04 (decision D-SCALE-CLAIMS): 47 endpoints and 39 destination models carried traffic; 73 system.ai models are callable through the gateway.

## How it is measured

`service_name` / `endpoint_name` dimensions in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` and the other tokenomics metric views (all planned); usage in `system.ai_gateway.usage`.

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/unity-gateway/concepts/
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* system.ai_gateway.usage
* Model services lakelink-frontier, lakelink-open, lakelink-telco, lakelink-classifier
