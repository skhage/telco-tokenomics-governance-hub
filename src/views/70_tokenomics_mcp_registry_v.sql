-- Lakelink Mobile AI Tokenomics Hub: MCP service registry (X2-DE-MCP-REGISTRY-VIEW, @data-engineer, 2026-12-13)
-- uc_standards.md section 7. Sources: UC MCP registry REST (snapshot table below) + system.ai_gateway.usage.
-- Reuse check: no system table exposes the MCP registry (system.information_schema has only connections /
-- connection_privileges); a view cannot call REST, so a REST snapshot table feeds the view, following the
-- tokenomics_callable_model_catalog precedent. Refresh: X2-DE-TOOL-SNAPSHOT daily job appends a new snapshot_ts batch.
-- Snapshot writer (Python): GET /api/2.1/unity-catalog/mcp-services, /permissions/mcp_service/<name>,
-- /effective-permissions/mcp_service/<name>; identities hashed before write with the tokenomics_mask_requester
-- builder-form salt (user-/sp- + 8 hex of sha2('lakelink-mobile-tokenomics-v1:'||lower(principal))); groups other
-- than telco-builders/telco-sellers stored as 'Other Lakelink Mobile group'; names aliased with
-- tokenomics_alias_asset(asset_name => ..., asset_type => 'mcp_service') (named args, see DP-DE-ALIAS-ASSET-ARGORDER).
-- Comment text and tool descriptions are never stored.

CREATE TABLE IF NOT EXISTS cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot (
  snapshot_ts TIMESTAMP COMMENT 'UTC time the registry snapshot ran (one batch per run; the registry view reads the latest).',
  service_id STRING COMMENT 'Unity Catalog MCP service id (UUID). Join key to system.ai_gateway.usage.service_id. Not identifying.',
  asset_full_name STRING COMMENT 'MCP service UC name after PR-8 (tokenomics_alias_asset): system.ai.* and Lakelink Mobile names pass through; others become Partner mcp_service <hash>.',
  is_system_mcp BOOLEAN COMMENT 'TRUE when the service is a built-in system.ai MCP service.',
  is_project_asset BOOLEAN COMMENT 'TRUE when the service is in cdm_tmforum.tokenomics or its name starts with lakelink (uc_standards 7.2).',
  owner_key STRING COMMENT 'Effective owner after PR-1 builder form (user-xxxxxxxx / sp-xxxxxxxx; telco groups by name, other groups as Other Lakelink Mobile group). No raw identity is stored.',
  owner_kind STRING COMMENT 'Owner principal kind: user, service_principal or group.',
  create_time TIMESTAMP COMMENT 'UTC time the MCP service was created (registry API).',
  update_time TIMESTAMP COMMENT 'UTC time the MCP service was last updated (registry API).',
  has_comment BOOLEAN COMMENT 'TRUE when the service has a registry comment. The comment text itself is never stored (uc_standards 7.3).',
  tool_selector_count INT COMMENT 'Number of tools allowed by include_tool_selectors; NULL when the service exposes all server tools (no selector).',
  rate_limit_count INT COMMENT 'Number of rate limits configured on the service (0 = none).',
  grants ARRAY<STRUCT<grantee_key:STRING, grantee_kind:STRING, privileges:ARRAY<STRING>, is_direct:BOOLEAN>> COMMENT 'Grants on the service: grantee after PR-1 / group rule 7.2, kind, UC privileges, and is_direct (FALSE = inherited from catalog or schema, from the effective-permissions API).',
  grants_read_ok BOOLEAN COMMENT 'TRUE when the permissions APIs returned for this service; FALSE means grants are unknown, not empty.')
COMMENT 'Lakelink Mobile AI Tokenomics Hub: append-only snapshot of the Unity Catalog MCP service registry (no system table exposes it). Grain: one row per snapshot_ts and MCP service. Source: GET /api/2.1/unity-catalog/mcp-services, /permissions/mcp_service and /effective-permissions/mcp_service. Privacy: PR-1 identities hashed before write, PR-8 names aliased, no free-text comments or tool descriptions. Feeds tokenomics_mcp_registry_v. Owner @data-engineer (X2-DE-MCP-REGISTRY-VIEW). [telco_project=tokenomics_governance_hub]';

ALTER TABLE cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot SET TAGS ('telco_project' = 'tokenomics_governance_hub', 'tokenomics_layer' = 'governance', 'tokenomics_owner' = 'data-engineer');
ALTER TABLE cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot ALTER COLUMN asset_full_name SET TAGS ('tokenomics_pii' = 'masked');
ALTER TABLE cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot ALTER COLUMN owner_key SET TAGS ('tokenomics_pii' = 'masked');
ALTER TABLE cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot ALTER COLUMN grants SET TAGS ('tokenomics_pii' = 'masked');

CREATE OR REPLACE VIEW cdm_tmforum.tokenomics.tokenomics_mcp_registry_v (
  asset_type COMMENT 'Always mcp_service (uc_standards 7.2 vocabulary).',
  asset_full_name COMMENT 'MCP service UC name after PR-8; PK with asset_type. FK -> tokenomics_mcp_service_snapshot.asset_full_name.',
  asset_display_name COMMENT 'Display name after PR-8 (short name for system.ai services, Partner mcp_service <hash> for others).',
  is_project_asset COMMENT 'TRUE when the service is a Lakelink Mobile project asset (uc_standards 7.2).',
  is_system_mcp COMMENT 'TRUE for built-in system.ai MCP services.',
  owner_key COMMENT 'Effective owner, PR-1: telco-builders see user-/sp- hash; others see Lakelink Mobile user / service label.',
  has_owner COMMENT 'TRUE when an effective owner is set.',
  has_comment COMMENT 'TRUE when the service has a registry comment (text not exposed).',
  tool_count COMMENT 'Tools allowed by include_tool_selectors; NULL when all server tools are exposed.',
  has_tool_selectors COMMENT 'TRUE when include_tool_selectors restricts the tool list.',
  rate_limit_count COMMENT 'Rate limits configured on the service (0 = none).',
  direct_grant_count COMMENT 'Principals with a direct grant on the service.',
  execute_grantee_count COMMENT 'Principals (direct or inherited) holding EXECUTE or ALL_PRIVILEGES.',
  execute_group_grantee_count COMMENT 'Of execute_grantee_count, how many are groups (members not resolved).',
  execute_principals_zero_calls_w30 COMMENT 'Users/SPs holding EXECUTE or ALL_PRIVILEGES with 0 calls to this service in W30 (least-privilege input; groups excluded).',
  grants_read_ok COMMENT 'FALSE when the permissions API failed; grant counts are then unknown, not zero.',
  calls_w30 COMMENT 'Gateway calls in W30 = [2026-11-04, 2026-12-04) UTC, this workspace.',
  tool_named_calls_w30 COMMENT 'W30 calls with mcp_metadata.tool_name populated (tool-level coverage; not a full tool audit).',
  distinct_tools_w30 COMMENT 'Distinct tool names seen in W30.',
  distinct_callers_w30 COMMENT 'Distinct requesters in W30.',
  error_calls_w30 COMMENT 'W30 calls with status_code >= 400.',
  auth_modes_w30 COMMENT 'Distinct auth_mode values on W30 calls. Data gap 2026-12-13: auth_mode is NULL on all 78,222 W30 MCP rows and the registry API exposes no auth mode, so this is empty until the platform populates it.',
  last_used_w30_time COMMENT 'Last call inside W30 (UTC).',
  calls_live COMMENT 'Calls from 2026-12-04 00:00 UTC onward (LIVE); never add to calls_w30.',
  last_used_time COMMENT 'Last call at any time since 2026-11-04 (UTC); NULL = no calls.',
  live_as_of_time COMMENT 'Latest event_time in system.ai_gateway.usage when queried (LIVE freshness).',
  created_time COMMENT 'UTC time the service was created.',
  updated_time COMMENT 'UTC time the service was last updated.',
  snapshot_ts COMMENT 'Registry snapshot the row comes from (tokenomics_mcp_service_snapshot).',
  claim_label COMMENT 'MEASURED (D-SCALE-CLAIMS): from real registry and gateway telemetry.')
COMMENT 'Lakelink Mobile AI Tokenomics Hub: MCP service registry. Grain: one row per MCP service (latest snapshot). Source: tokenomics_mcp_service_snapshot (UC MCP registry + grants) joined to system.ai_gateway.usage on service_id (MCP_SERVICE, this workspace only). Activity: W30 = [2026-11-04, 2026-12-04) UTC plus LIVE columns from 2026-12-04, never summed. Claim label MEASURED. Privacy: PR-1 identities, PR-8 names, no free text. Owner @data-engineer (X2-DE-MCP-REGISTRY-VIEW). [telco_project=tokenomics_governance_hub]'
AS
WITH s AS (SELECT * FROM cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot
           WHERE snapshot_ts = (SELECT max(snapshot_ts) FROM cdm_tmforum.tokenomics.tokenomics_mcp_service_snapshot)),
u AS (SELECT service_id, event_time, status_code, auth_mode, mcp_metadata.tool_name AS tool_name,
        concat(CASE WHEN requester_type = 'SERVICE_PRINCIPAL' THEN 'sp-' ELSE 'user-' END,
               substr(sha2(concat('lakelink-mobile-tokenomics-v1:', lower(requester)), 256), 1, 8)) AS requester_key,
        event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00' AS in_w30
      FROM system.ai_gateway.usage
      WHERE workspace_id = '7474656585748611' AND service_type = 'MCP_SERVICE' AND event_time >= TIMESTAMP'2026-11-04 00:00:00'),
ua AS (SELECT service_id,
        count_if(in_w30) AS calls_w30, count_if(in_w30 AND tool_name IS NOT NULL) AS tool_named_calls_w30,
        count(DISTINCT CASE WHEN in_w30 THEN tool_name END) AS distinct_tools_w30,
        count(DISTINCT CASE WHEN in_w30 THEN requester_key END) AS distinct_callers_w30,
        count_if(in_w30 AND status_code >= 400) AS error_calls_w30,
        array_sort(array_distinct(collect_list(CASE WHEN in_w30 THEN auth_mode END))) AS auth_modes_w30,
        max(CASE WHEN in_w30 THEN event_time END) AS last_used_w30_time,
        count_if(NOT in_w30) AS calls_live, max(event_time) AS last_used_time,
        collect_set(CASE WHEN in_w30 THEN requester_key END) AS callers_w30
      FROM u GROUP BY service_id),
g AS (SELECT s.service_id,
        count(DISTINCT CASE WHEN gr.is_direct THEN gr.grantee_key END) AS direct_grant_count,
        count(DISTINCT CASE WHEN arrays_overlap(gr.privileges, array('EXECUTE','ALL_PRIVILEGES')) THEN gr.grantee_key END) AS execute_grantee_count,
        count(DISTINCT CASE WHEN arrays_overlap(gr.privileges, array('EXECUTE','ALL_PRIVILEGES')) AND gr.grantee_kind = 'group' THEN gr.grantee_key END) AS execute_group_grantee_count,
        collect_set(CASE WHEN arrays_overlap(gr.privileges, array('EXECUTE','ALL_PRIVILEGES')) AND gr.grantee_kind <> 'group' THEN gr.grantee_key END) AS exec_principals
      FROM s LATERAL VIEW OUTER explode(s.grants) x AS gr GROUP BY s.service_id)
SELECT 'mcp_service' AS asset_type, s.asset_full_name,
  CASE WHEN s.is_system_mcp THEN regexp_replace(s.asset_full_name, '^system\\.ai\\.', '') ELSE s.asset_full_name END AS asset_display_name,
  s.is_project_asset, s.is_system_mcp,
  CASE WHEN s.owner_key IS NULL THEN NULL WHEN s.owner_kind = 'group' OR is_account_group_member('telco-builders') THEN s.owner_key
       WHEN s.owner_kind = 'service_principal' THEN 'Lakelink Mobile service' ELSE 'Lakelink Mobile user' END AS owner_key,
  s.owner_key IS NOT NULL AS has_owner, s.has_comment,
  s.tool_selector_count AS tool_count, s.tool_selector_count IS NOT NULL AS has_tool_selectors, s.rate_limit_count,
  CASE WHEN s.grants_read_ok THEN g.direct_grant_count END AS direct_grant_count,
  CASE WHEN s.grants_read_ok THEN g.execute_grantee_count END AS execute_grantee_count,
  CASE WHEN s.grants_read_ok THEN g.execute_group_grantee_count END AS execute_group_grantee_count,
  CASE WHEN s.grants_read_ok THEN size(array_except(g.exec_principals, coalesce(ua.callers_w30, array()))) END AS execute_principals_zero_calls_w30,
  s.grants_read_ok,
  coalesce(ua.calls_w30, 0) AS calls_w30, coalesce(ua.tool_named_calls_w30, 0) AS tool_named_calls_w30,
  coalesce(ua.distinct_tools_w30, 0) AS distinct_tools_w30, coalesce(ua.distinct_callers_w30, 0) AS distinct_callers_w30,
  coalesce(ua.error_calls_w30, 0) AS error_calls_w30, coalesce(ua.auth_modes_w30, array()) AS auth_modes_w30,
  ua.last_used_w30_time, coalesce(ua.calls_live, 0) AS calls_live, ua.last_used_time,
  (SELECT max(event_time) FROM system.ai_gateway.usage WHERE workspace_id = '7474656585748611' AND event_time >= current_timestamp() - INTERVAL 7 DAYS) AS live_as_of_time,
  s.create_time AS created_time, s.update_time AS updated_time, s.snapshot_ts, 'MEASURED' AS claim_label
FROM s LEFT JOIN g ON g.service_id = s.service_id LEFT JOIN ua ON ua.service_id = s.service_id;

ALTER VIEW cdm_tmforum.tokenomics.tokenomics_mcp_registry_v SET TAGS ('telco_project' = 'tokenomics_governance_hub', 'tokenomics_layer' = 'governance', 'tokenomics_owner' = 'data-engineer');
ALTER VIEW cdm_tmforum.tokenomics.tokenomics_mcp_registry_v ALTER COLUMN asset_full_name SET TAGS ('tokenomics_pii' = 'masked');
ALTER VIEW cdm_tmforum.tokenomics.tokenomics_mcp_registry_v ALTER COLUMN asset_display_name SET TAGS ('tokenomics_pii' = 'masked');
ALTER VIEW cdm_tmforum.tokenomics.tokenomics_mcp_registry_v ALTER COLUMN owner_key SET TAGS ('tokenomics_pii' = 'masked');
