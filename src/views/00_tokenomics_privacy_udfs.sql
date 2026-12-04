-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-04 by @devops (S1-DEVOPS-BUNDLE-SQL); object owner @data-engineer (S1-USAGE-VIEWS).
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${requester_hash_salt}=salt kept in UC only, never committed (see privacy_rules.md PR-1).
-- Tag after create: ALTER FUNCTION is not taggable; the schema carries telco_project = tokenomics_governance_hub.
-- Run order: this file first (views 10/20/30 call these functions).

CREATE OR REPLACE FUNCTION ${catalog}.${schema}.tokenomics_mask_requester(requester STRING, requester_type STRING)
RETURNS STRING
COMMENT 'Lakelink Mobile privacy rule PR-1 (S1-PRIVACY-RULES). Returns a pseudonymous requester key, never the raw email or service principal id. telco-builders see a stable salted hash key (user-xxxxxxxx / sp-xxxxxxxx) for per-requester analysis; everyone else, incl. telco-sellers, sees only the group label Lakelink Mobile user / Lakelink Mobile service.'
RETURN
CASE
  WHEN requester IS NULL THEN NULL
  WHEN is_account_group_member('telco-builders') THEN
    concat(CASE WHEN requester_type = 'SERVICE_PRINCIPAL' THEN 'sp-' ELSE 'user-' END,
           substr(sha2(concat('${requester_hash_salt}:', lower(requester)), 256), 1, 8))
  ELSE CASE WHEN requester_type = 'SERVICE_PRINCIPAL' THEN 'Lakelink Mobile service' ELSE 'Lakelink Mobile user' END
END;

CREATE OR REPLACE FUNCTION ${catalog}.${schema}.tokenomics_alias_endpoint(endpoint_name STRING, destination_model STRING)
RETURNS STRING
COMMENT 'Lakelink Mobile privacy rule PR-2 (S1-PRIVACY-RULES). Allowlist aliasing of gateway endpoint names. Pass through: system.ai.* model services, databricks-* Foundation Model API endpoints, and Lakelink Mobile-owned services (catalog cdm_tmforum.tokenomics.* or names starting lakelink). Every other endpoint (other demos, other customers) becomes Partner workload - <model>, so no third-party name reaches a Lakelink Mobile surface.'
RETURN
CASE
  WHEN endpoint_name IS NULL THEN NULL
  WHEN endpoint_name LIKE 'system.ai.%' OR endpoint_name LIKE 'databricks-%'
    OR endpoint_name LIKE '${catalog}.${schema}.%' OR lower(endpoint_name) LIKE 'lakelink%' THEN endpoint_name
  ELSE concat('Partner workload - ', coalesce(regexp_replace(destination_model, '^system\\.ai\\.', ''), 'unknown model'))
END;

CREATE OR REPLACE FUNCTION ${catalog}.${schema}.tokenomics_safe_request_tags(request_tags MAP<STRING,STRING>)
RETURNS MAP<STRING, STRING>
COMMENT 'Lakelink Mobile privacy rule PR-3 (S1-PRIVACY-RULES). Keeps only allowlisted request_tags keys (lakelink_team, lakelink_app, lakelink_use_case, demo) whose values are set by Lakelink Mobile callers; drops everything else (org, source, team, app, user_id, benchmark ids) because those values carry internal team, tool or person names.'
RETURN
map_filter(request_tags, (k, v) -> k IN ('lakelink_team', 'lakelink_app', 'lakelink_use_case', 'demo'));
