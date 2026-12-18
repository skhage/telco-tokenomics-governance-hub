<!--
Discover Page mirror (Lakebase knowledge_assets asset_code PAGE-EXECUTE-GRANT, status created)
Owner role: @doc-sme | Tasks: S1-DOC-PAGES-CORE (2026-12-04), S3-DOC-PERMISSIONS-CONCEPT (revised 2026-12-16)
Live page: pages/9df5c93f-a779-4af3-818d-d97f82c80791 (DRAFT) in domain domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b (label per D-DOMAIN amendment)
-->

# EXECUTE grant on a model

**State:** DRAFT (a human publishes)
**Description:** The Unity Catalog privilege that lets a user or group call a model or model service; it is inherited from the catalog and schema.
**Synonyms:** EXECUTE privilege; model allow-list; model permission; model service access

## Definition

An EXECUTE grant is the Unity Catalog EXECUTE privilege that lets a user or group call a model or model service. Granting EXECUTE only on approved models creates an allow-list.

EXECUTE follows Unity Catalog privilege inheritance: a grant on a catalog applies to every current and future schema and object in it, and a grant on a schema applies to every object in that schema. A Lakelink Mobile model service in `cdm_tmforum.tokenomics` can therefore be called by anyone holding EXECUTE (or ALL_PRIVILEGES) on the service, on the schema `cdm_tmforum.tokenomics`, or on the catalog `cdm_tmforum`. Revoking EXECUTE on the schema does not remove EXECUTE that the same group holds on the catalog. See the Page "Privilege inheritance".

## Business use

Lakelink Mobile grants model access by group: `telco-builders` (full) and `telco-sellers` (viewer), scoped to project schemas (CEO directive #8). Decision D-SELLER-EXECUTE says sellers should not call model services. Current grants (LIVE, read 2026-12-16 from `tokenomics_gov_model_service_access_v`): `telco-sellers` still holds EXECUTE on both the catalog `cdm_tmforum` and the schema `cdm_tmforum.tokenomics`, so sellers can still call the Lakelink Mobile model services. The catalog grant is shared with other projects and is a CEO decision (S3-CEO-SELLER-CATALOG-EXECUTE). Until it changes, demo surfaces show the grant matrix as "current grants" and make no seller-403 claim.

## How it is measured

In the metric view `cdm_tmforum.tokenomics.tokenomics_governance_metrics` (rows with `measurement_source = 'model_service_access'`, LIVE current grants, no date filter):
* `invoke_capable_grantee_labels` (KPI-MODEL-SERVICE-ACCESS-EXPOSURE): distinct masked grantee labels that can call the model services, sliced by `grant_scope`.
* `invoke_capable_named_groups`: named groups (telco-builders, telco-sellers, account users) that can call them.
* `seller_invoke_grant_scopes`: scopes where telco-sellers can call them; target 0.
* `permission_denied_rate`: share of gateway requests rejected with HTTP 401/403, evidence that the grants are enforced.

## Links on the live Page (added 2026-12-16; link ids from create responses)

**SOURCE**
* https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/model-uc-permissions/ (64271033-6ab5-429b-a8f0-d43cdeb465c5, existed since 2026-12-11)
* https://docs.databricks.com/aws/en/data-governance/unity-catalog/access-control/permissions-concepts/ (9199b72b-faf1-4c85-9b4d-7aa3e346cdf1)

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics (1c22ac42-e118-4786-837e-4cab1af21173)
* cdm_tmforum.tokenomics.tokenomics_gov_model_service_access_v (b0bbf6a9-7e12-46c8-9c73-596fea5475d4)
* Page: Privilege inheritance, pages/3ea653dc-bb84-4ec1-bca5-d88f99ed8bf6 (0c86e411-e1a9-4f22-8efc-db50cb3f13b3)
