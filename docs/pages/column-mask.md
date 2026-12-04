<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-COLUMN-MASK)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Column mask

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A Unity Catalog function on a column that changes what each user sees, such as hashing requester identity.
**Synonyms:** data mask; dynamic masking; masked requester

## Definition

A column mask is a Unity Catalog function applied to a column that changes what each user sees at query time, for example hashing requester identity for users outside an approved group.

## Business use

Lakelink Mobile demo views mask requester identity and alias endpoint names that carry other customers' names, so `telco-sellers` see masked values. This is part of the permissions story (decision D-SCOPE-REAL-USAGE).

## How it is measured

Applied on the masked usage view (task S1-USAGE-VIEWS); masked-identity share in `cdm_tmforum.tokenomics.tokenomics_governance_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/data-governance/unity-catalog/access-control/index/
* Decision D-SCOPE-REAL-USAGE

**RELATED_ASSETS**
* Masked usage view (task S1-USAGE-VIEWS, planned)
* cdm_tmforum.tokenomics.tokenomics_governance_metrics (planned)
