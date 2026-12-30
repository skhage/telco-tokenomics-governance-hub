-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-04 by @devops (S1-DEVOPS-BUNDLE-SQL); object owner @data-engineer (S1-USAGE-VIEWS).
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_gateway_usage_v (
  request_id COMMENT 'Gateway request identifier (PR-5: only id kept; used for counts and trace joins).',
  event_time COMMENT 'UTC time the request was received by Unity Gateway.',
  event_date COMMENT 'UTC date of event_time, for daily rollups.',
  endpoint_name COMMENT 'Gateway endpoint or model service name, aliased per PR-2 (non-allowlisted names shown as Partner workload - <model>).',
  service_name COMMENT 'Unity Gateway service name, aliased per PR-2.',
  billed_endpoint COMMENT 'Name used to join billing: system.ai.* services map to their destination name without the system.ai. prefix, else the aliased endpoint_name.',
  service_type COMMENT 'Unity Gateway service type (e.g. model service, MCP).',
  destination_type COMMENT 'Type of destination that served the request.',
  destination_model COMMENT 'Model that served the request.',
  api_type COMMENT 'API surface called (chat, completions, embeddings, responses, etc.).',
  requester_key COMMENT 'Pseudonymous requester (PR-1): telco-builders see a salted hash key user-/sp-xxxxxxxx; everyone else sees Lakelink Mobile user/service.',
  requester_type COMMENT 'USER or SERVICE_PRINCIPAL.',
  request_tags COMMENT 'Request tags filtered to Lakelink Mobile keys only (PR-3): lakelink_team, lakelink_app, lakelink_use_case, demo, plus team and cost_center for showback attribution.',
  endpoint_tags COMMENT 'Endpoint tags filtered to telco_project, lakelink_team and lakelink_cost_center (PR-6, D-FALLBACK-TAG-KEYS).',
  service_tags COMMENT 'Service tags filtered to telco_project, lakelink_team and lakelink_cost_center (PR-6, D-FALLBACK-TAG-KEYS).',
  status_code COMMENT 'HTTP status returned to the caller.',
  is_error COMMENT 'TRUE when status_code >= 400.',
  latency_ms COMMENT 'End-to-end latency in milliseconds.',
  time_to_first_byte_ms COMMENT 'Time to first byte in milliseconds (streaming).',
  input_tokens COMMENT 'Input (prompt) tokens.',
  output_tokens COMMENT 'Output (completion) tokens.',
  total_tokens COMMENT 'Total tokens (input + output).',
  cache_read_input_tokens COMMENT 'Input tokens served from prompt cache.',
  cache_creation_input_tokens COMMENT 'Input tokens written to prompt cache.',
  output_reasoning_tokens COMMENT 'Reasoning tokens within output.',
  routing_attempts COMMENT 'Routing attempts (priority, action, aliased destination, status, error, latency) for fallback/traffic-split evidence.',
  service_policy_results COMMENT 'Service policy (guardrail) decisions: name, phase, decision.',
  auth_mode COMMENT 'Authentication mode used by the caller.')
COMMENT 'Lakelink Mobile Tokenomics Hub: masked request-level view over built-in system.ai_gateway.usage for workspace ${workspace_id} only. Applies privacy rules PR-1..PR-6 (resources/privacy_rules.md); drops ip_address, user_agent, url, creator/created_by, rate-limit principals, source_details and other ids. Real usage only, no synthetic rows. Owner @data-engineer (S1-USAGE-VIEWS). [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS SELECT
  u.request_id,
  u.event_time,
  to_date(u.event_time) AS event_date,
  ${catalog}.${schema}.tokenomics_alias_endpoint(u.endpoint_name, u.destination_model) AS endpoint_name,
  ${catalog}.${schema}.tokenomics_alias_endpoint(u.service_name, u.destination_model) AS service_name,
  CASE WHEN u.endpoint_name LIKE 'system.ai.%' THEN replace(u.destination_name, 'system.ai.', '')
       ELSE ${catalog}.${schema}.tokenomics_alias_endpoint(u.endpoint_name, u.destination_model) END AS billed_endpoint,
  u.service_type,
  u.destination_type,
  u.destination_model,
  u.api_type,
  ${catalog}.${schema}.tokenomics_mask_requester(u.requester, u.requester_type) AS requester_key,
  u.requester_type,
  -- Tag keys kept for showback attribution (D-FALLBACK-TAG-KEYS); synced from live UC definition 2026-12-29 (CFO-Q-20261228-3).
  map_concat(
    ${catalog}.${schema}.tokenomics_safe_request_tags(u.request_tags),
    map_filter(u.request_tags, (k, v) -> k IN ('team', 'cost_center'))
  ) AS request_tags,
  map_filter(u.endpoint_tags, (k, v) -> k IN ('telco_project', 'lakelink_team', 'lakelink_cost_center')) AS endpoint_tags,
  map_filter(u.service_tags,  (k, v) -> k IN ('telco_project', 'lakelink_team', 'lakelink_cost_center')) AS service_tags,
  u.status_code,
  u.status_code >= 400 AS is_error,
  u.latency_ms,
  u.time_to_first_byte_ms,
  u.input_tokens,
  u.output_tokens,
  u.total_tokens,
  u.token_details.cache_read_input_tokens,
  u.token_details.cache_creation_input_tokens,
  u.token_details.output_reasoning_tokens,
  transform(u.routing_information.attempts, a -> named_struct(
    'priority', a.priority, 'action', a.action,
    'destination', CASE WHEN a.destination IS NULL THEN NULL
                        WHEN a.destination LIKE 'system.ai.%' OR a.destination LIKE 'databricks-%'
                          OR a.destination LIKE '${catalog}.${schema}.%' OR lower(a.destination) LIKE 'lakelink%' THEN a.destination
                        ELSE concat('Partner workload - ', coalesce(replace(u.destination_model, 'system.ai.', ''), 'unknown model')) END,
    'status_code', a.status_code, 'error_code', a.error_code, 'latency_ms', a.latency_ms)) AS routing_attempts,
  transform(coalesce(u.model_metadata.gateway_feature_results.service_policies,
                     u.model_provider_metadata.gateway_feature_results.service_policies),
            p -> named_struct('name', p.name, 'phase', p.phase, 'decision', p.decision)) AS service_policy_results,
  u.auth_mode
FROM system.ai_gateway.usage u
WHERE u.workspace_id = '${workspace_id}';
