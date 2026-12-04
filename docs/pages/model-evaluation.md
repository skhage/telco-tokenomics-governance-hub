<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-MODEL-EVALUATION)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Model evaluation

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Scoring model outputs on a benchmark with MLflow to compare accuracy, latency and cost per task across models.
**Synonyms:** MLflow evaluation; model comparison; benchmark

## Definition

Model evaluation is scoring model outputs on a benchmark with MLflow (`mlflow.genai.evaluate` with built-in scorers) to compare accuracy, latency and cost per task across models.

## Business use

Shows where a cheaper or telco-specific model matches or beats the frontier model, which justifies routing changes.

## How it is measured

Accuracy, latency p50/p99 and cost per task in `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` (planned, task S1-DOC-MV-QUALITY).

## Links to add when the Page is created

**SOURCE**
* Project plan: resources/project_plan.md
* Decision D-BUILTIN-FIRST

**RELATED_ASSETS**
* MLflow experiment Lakelink Model Comparison (planned)
* cdm_tmforum.tokenomics.tokenomics_model_quality_metrics (planned)
