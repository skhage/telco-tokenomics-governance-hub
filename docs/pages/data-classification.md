<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-DATA-CLASSIFICATION)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Data classification

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Labeling data and prompts by sensitivity so policies decide which models and users may handle them.
**Synonyms:** sensitivity label; data sensitivity; restricted data

## Definition

Data classification is labeling data and prompts by sensitivity (for example public, internal, restricted) so policies can decide which models and users may handle them.

## Business use

Restricted prompts, such as network topology or customer account details, may only reach approved model types; requests outside policy count as violations.

## How it is measured

Violations by classification in `cdm_tmforum.tokenomics.tokenomics_governance_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* Project plan: resources/project_plan.md
* https://docs.databricks.com/aws/en/data-governance/unity-catalog/access-control/index/

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics (planned)
* Page: Guardrail (service policy)
