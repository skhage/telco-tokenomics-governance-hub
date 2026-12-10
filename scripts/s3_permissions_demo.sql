-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- S3-PERMISSIONS-DEMO: who can call Lakelink Mobile model services (pillar 3, GOVERNANCE)
-- Owner: @ml-engineer. telco_project=tokenomics_governance_hub
-- Built-in only (directive #9): UC grants on catalog/schema/model service, the existing
-- governance view tokenomics_gov_model_service_access_v and the masked usage view
-- tokenomics_gateway_usage_v. No new table, view, notebook or app.
--
-- BOOTH COPY RULE (D-SELLER-EXECUTE): label step 1 as 'current grants'. Do NOT claim that
-- telco-sellers get a 403 until BOTH the schema revoke (S3-SELLER-SCHEMA-REVOKE) and the
-- catalog change (S3-CEO-SELLER-CATALOG-EXECUTE, CEO) are done. Today telco-sellers still
-- holds EXECUTE on catalog cdm_tmforum and schema cdm_tmforum.tokenomics.

-- STEP 1. Current grants (masked grantees, no emails or ids)
SELECT grant_scope, grantee_label, privilege_type, can_invoke_model_service, grantee_count
FROM cdm_tmforum.tokenomics.tokenomics_gov_model_service_access_v
ORDER BY grant_scope, grantee_label, privilege_type;

-- STEP 2. Grants as UC resolves them on each Lakelink Mobile model service.
-- Note: SHOW GRANTS ON MODEL SERVICE lists catalog-level grants only; schema-level grants
-- are in STEP 1. There are no direct grants on the services. Principal column shows emails:
-- run on the presenter screen only, never on the booth screen.
SHOW GRANTS ON MODEL SERVICE cdm_tmforum.tokenomics.`lakelink-frontier`;
SHOW GRANTS ON MODEL SERVICE cdm_tmforum.tokenomics.`lakelink-open`;
SHOW GRANTS ON MODEL SERVICE cdm_tmforum.tokenomics.`lakelink-telco`;

-- STEP 3. Masked usage per group. Run as a telco-builders member: requester_key shows
-- hashed user-xxxxxxxx / sp-xxxxxxxx keys. Run as a telco-sellers member (seller test SP,
-- S3-ML-SELLER-TEST-SP): expect 0 hashed keys and only 'Lakelink Mobile user' /
-- 'Lakelink Mobile service' labels (test T1g in tests/sprint1_validation.sql).
SELECT service_name, requester_type, auth_mode,
       count(*) AS requests,
       sum(CASE WHEN requester_key RLIKE '^(user|sp)-[0-9a-f]{8}$' THEN 1 ELSE 0 END) AS hashed_keys,
       sum(CASE WHEN requester_key LIKE '%@%' THEN 1 ELSE 0 END) AS email_keys,
       sum(CASE WHEN status_code IN (401, 403) THEN 1 ELSE 0 END) AS denied,
       max(event_time) AS last_event
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE coalesce(service_name, endpoint_name) ILIKE '%lakelink%'
GROUP BY ALL
ORDER BY requests DESC;

-- STEP 4. The 403. Call a Lakelink Mobile model service as a principal with NO EXECUTE
-- (seller test SP once sellers lose EXECUTE, or any principal outside both groups):
--   POST /ai-gateway/mlflow/v1/chat/completions  model=cdm_tmforum.tokenomics.lakelink-frontier
-- Expected: HTTP 403. The denial then appears as PERMISSION_DENIED in
-- cdm_tmforum.tokenomics.tokenomics_gov_request_outcomes_v (ingestion lag up to ~1h).
-- PENDING: no principal without EXECUTE has been set up yet (S3-ML-SELLER-TEST-SP).
