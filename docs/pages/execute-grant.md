<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-EXECUTE-GRANT)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# EXECUTE grant on a model

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** The Unity Catalog privilege that lets a user or group call a model or model service, used as a model allow-list.
**Synonyms:** model permission; EXECUTE privilege; model allow-list

## Definition

An EXECUTE grant is the Unity Catalog EXECUTE privilege that lets a user or group call a model or model service. Granting EXECUTE only on approved models creates an allow-list.

## Business use

Lakelink Mobile grants model access by group: `telco-builders` (full) and `telco-sellers` (viewer), scoped to project schemas (CEO directive #8).

## How it is measured

Permission denials and grants per service in `cdm_tmforum.tokenomics.tokenomics_governance_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/model-uc-permissions/
* CEO directive #8

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics (planned)
* Groups telco-builders, telco-sellers
