<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-TELCO-SPECIFIC-MODEL)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Telco-specific model (WirelessGPT)

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A smaller model specialized for telecom tasks; WirelessGPT is Lakelink Mobile's telco model, served as lakelink-telco.
**Synonyms:** WirelessGPT; telco model; domain-specific model; lakelink-telco

## Definition

A telco-specific model is a smaller model specialized for telecom tasks through a telco system prompt or fine-tuning. In this demo WirelessGPT is Lakelink Mobile's telco-specialized model, served as the `lakelink-telco` model service.

## Business use

Shows that more use cases can run on a cheaper, domain-fit model available through the same governed gateway (empowerment pillar). The project plan expects it to beat frontier models on telco classification; that claim is confirmed only by the MLflow model comparison.

## How it is measured

Adoption (requests, tokens) in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` and accuracy vs cost per task in `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` from MLflow evaluations (both planned).

## Links to add when the Page is created

**SOURCE**
* Project plan: resources/project_plan.md

**RELATED_ASSETS**
* Model service lakelink-telco
* cdm_tmforum.tokenomics.tokenomics_model_quality_metrics (planned)
* MLflow experiment Lakelink Model Comparison (planned)
