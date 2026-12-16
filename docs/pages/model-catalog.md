<!-- PAGE-MODEL-CATALOG | status: drafted (scheduled run 2026-12-11, @doc-sme, S1-DOC-KPI-EMPOWERMENT). Domain 'Lakelink Mobile' does not exist yet (D-DOMAIN); create as DRAFT in an interactive session. -->

**Domain:** Lakelink Mobile
**Title:** Model catalog
**Description:** The governed list of models Lakelink Mobile teams can call through Unity Gateway, versus the models that actually served traffic.
**Synonyms:** callable models, gateway model list, system.ai models, destination models

## Definition
The model catalog is the set of models a Lakelink Mobile team can call through Unity Gateway: system.ai pay-per-token models listed by the gateway models API, plus the Lakelink Mobile model services registered in Unity Catalog. A destination model is a model that actually served at least one request, as recorded in the gateway usage system table. The catalog says what is available; destination models say what is used.

## Business use
The gap between callable and used models shows unused choice (for example cheaper or telco-specific models no team calls yet). It feeds routing decisions and shows the empowerment pillar: one governed catalog instead of per-project provider contracts.

## How it is measured
* Callable models: 73 system.ai models via GET /ai-gateway/v1/models (baseline 2026-12-03, D-SCOPE-REAL-USAGE). A catalog view is pending (S1-MODEL-CATALOG, @ml-engineer).
* Destination models in use: metric view `cdm_tmforum.tokenomics.tokenomics_empowerment_metrics`, measure `distinct_destination_models` = 39 names, grouped into 7 families by `model_family` (rule v1). Label: MEASURED W30: Nov 4 - Dec 3, 2026 (UTC).
* Names are counted as recorded, so one model can appear twice (display name and endpoint id). Use `model_family` for a normalized view.

**SOURCE links:** https://docs.databricks.com/aws/en/ai-gateway/
**RELATED_ASSETS links:** cdm_tmforum.tokenomics.tokenomics_empowerment_metrics ; cdm_tmforum.tokenomics.tokenomics_w30_usage_agg ; PAGE-EMPOWERMENT ; PAGE-MODEL-TIER ; PAGE-MODEL-SERVICE
