-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-28 by @data-engineer (S1-DE-VIEW-DDL-MARKER); object owner @data-engineer.
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_gov_model_service_access_v (
  grant_scope COMMENT 'Securable the grant sits on: cdm_tmforum (catalog) or cdm_tmforum.tokenomics (schema). Lakelink Mobile model services (lakelink-frontier, lakelink-open, lakelink-telco) inherit these grants.',
  grantee_label COMMENT 'Masked grantee: telco-builders, telco-sellers and account users shown by name; others shown as Individual user, Service principal or Other group (no emails or ids).',
  privilege_type COMMENT 'Privilege granted (EXECUTE or ALL_PRIVILEGES lets the grantee call a model service; MANAGE lets it change grants).',
  can_invoke_model_service COMMENT 'True when the privilege lets the grantee call a model service in cdm_tmforum.tokenomics (EXECUTE or ALL_PRIVILEGES).',
  grantee_count COMMENT 'Number of distinct grantees behind this masked label.')
COMMENT 'Lakelink Mobile governance evidence (S3-GOV-QUERY): who can call Lakelink Mobile model services. Source: system.information_schema.catalog_privileges and schema_privileges (model service privileges are inherited from catalog/schema; direct service grants are checked with SHOW GRANTS ON MODEL SERVICE). Principals masked per privacy_rules.md. [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS WITH g AS (
  SELECT 'cdm_tmforum (catalog)' AS grant_scope, grantee, privilege_type FROM system.information_schema.catalog_privileges WHERE catalog_name = 'cdm_tmforum'
  UNION ALL
  SELECT 'cdm_tmforum.tokenomics (schema)', grantee, privilege_type FROM system.information_schema.schema_privileges WHERE catalog_name = 'cdm_tmforum' AND schema_name = 'tokenomics')
SELECT grant_scope,
       CASE WHEN grantee IN ('telco-builders','telco-sellers','account users') THEN grantee
            WHEN grantee LIKE '%@%' THEN 'Individual user'
            WHEN grantee RLIKE '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN 'Service principal'
            ELSE 'Other group' END AS grantee_label,
       privilege_type,
       privilege_type IN ('EXECUTE','ALL_PRIVILEGES') AS can_invoke_model_service,
       count(DISTINCT grantee) AS grantee_count
FROM g WHERE privilege_type IN ('EXECUTE','ALL_PRIVILEGES','MANAGE')
GROUP BY ALL;
