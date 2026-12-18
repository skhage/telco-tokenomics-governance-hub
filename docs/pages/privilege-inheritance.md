<!--
Discover Page mirror (Lakebase knowledge_assets asset_code PAGE-PRIVILEGE-INHERITANCE, status created)
Owner role: @doc-sme | Task: S3-DOC-PERMISSIONS-CONCEPT | Created: 2026-12-16
Live page: pages/3ea653dc-bb84-4ec1-bca5-d88f99ed8bf6 (DRAFT) in domain domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b (label per D-DOMAIN amendment)
-->

# Privilege inheritance

**State:** DRAFT (a human publishes)
**Description:** How a Unity Catalog grant on a catalog or schema flows down to every object in it, including Lakelink Mobile model services.
**Synonyms:** grant inheritance; inherited privileges; catalog-level grant; schema-level grant

## Definition

Privilege inheritance is the Unity Catalog rule that a privilege granted on a parent object applies automatically to all current and future child objects. A privilege granted on a catalog applies to all schemas in that catalog and all objects in those schemas; a privilege granted on a schema applies to all objects in that schema. Privileges granted on the metastore do not inherit (READ METADATA is the documented exception), and ownership does not inherit.

Because a grant can sit at more than one level, a principal keeps a privilege until every grant that gives it is removed. Revoking a privilege on a schema does not cancel the same privilege granted on its catalog.

## Business use

Lakelink Mobile model services (for example `lakelink-frontier`, `lakelink-open`, `lakelink-telco`) live in the schema `cdm_tmforum.tokenomics`, so they inherit EXECUTE from that schema and from the catalog `cdm_tmforum`. The governance story uses this to explain why the planned schema-level revoke for `telco-sellers` (S3-SELLER-SCHEMA-REVOKE) is not enough on its own: sellers also hold catalog-level EXECUTE, which other projects share, so the fix needs a CEO decision on the catalog grant (S3-CEO-SELLER-CATALOG-EXECUTE, decision D-SELLER-EXECUTE).

## How it is measured

The metric view `cdm_tmforum.tokenomics.tokenomics_governance_metrics` reports access by grant level from current catalog and schema grants (`measurement_source = 'model_service_access'`, LIVE): slice `invoke_capable_grantee_labels` (KPI-MODEL-SERVICE-ACCESS-EXPOSURE) and `seller_invoke_grant_scopes` by `grant_scope` to see whether exposure comes from the catalog, the schema, or both. On 2026-12-16 `seller_invoke_grant_scopes` = 2 (catalog and schema); a schema revoke alone would leave 1.

## Links on the live Page (added 2026-12-16; link ids from create responses)

**SOURCE**
* https://docs.databricks.com/aws/en/data-governance/unity-catalog/access-control/permissions-concepts/ (d06916e5-d998-4898-b345-2355b5acea42)

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics (e14b8f06-e9b9-4522-9be5-b1788d7b350e)
* cdm_tmforum.tokenomics.tokenomics_gov_model_service_access_v (0e6dde95-b41e-4ada-8aca-0db3773f9385)
* Page: EXECUTE grant on a model, pages/9df5c93f-a779-4af3-818d-d97f82c80791 (5ee862cb-cb5e-4d88-ab65-0475fbfe820f)
