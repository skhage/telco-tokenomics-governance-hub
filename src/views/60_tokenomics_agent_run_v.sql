-- Lakelink Mobile AI Tokenomics Hub: tokenomics_agent_run_v (X1-DE-AGENT-RUN-VIEW, owner @data-engineer)
-- v1 = SESSION PROXY over system.ai_gateway.usage session_metadata (no populated OTel spans yet; X-HUMAN-TRACE-TABLE).
-- Tags (applied 2026-12-12): telco_project=tokenomics_governance_hub, tokenomics_layer=telemetry_view; column tag tokenomics_pii=masked on run_key, run_as_key.
CREATE OR REPLACE VIEW cdm_tmforum.tokenomics.tokenomics_agent_run_v (
  run_key COMMENT 'PR-5/PR-1: salted sha2 hash (16 hex) of session_metadata.client_session_id plus client_subagent_id. Raw session ids never leave the view. PK with run_source.',
  run_source COMMENT 'otel_trace or session_proxy. Always session_proxy until X-HUMAN-TRACE-TABLE lands.',
  claim_label COMMENT 'D-SCALE-CLAIMS: MEASURED, LIVE or PROXY. session_proxy rows are always PROXY.',
  run_window COMMENT 'Window of run_start_time: W30 = [2026-11-04, 2026-12-04) UTC, LIVE = from 2026-12-04, PRE_W30 = earlier. Never sum W30 and LIVE together (D-MV-W30-ONLY).',
  is_subagent_run COMMENT 'TRUE when the run is a client subagent (session_metadata.client_subagent_id is set).',
  coding_agent COMMENT 'Client agent product reported in session_metadata.coding_agent (e.g. claude-code, codex), passed through.',
  surface COMMENT 'Client surface reported in session_metadata.surface, passed through (most frequent value in the run).',
  run_as_key COMMENT 'PR-1: masked requester the run calls the gateway as (tokenomics_mask_requester). Never a raw email or SP id.',
  run_as_type COMMENT 'service_principal, user or unknown (from requester_type).',
  is_human_identity COMMENT 'TRUE when run_as_type = user (identity hygiene).',
  run_start_time COMMENT 'UTC time of the first gateway request in the run.',
  run_end_time COMMENT 'UTC time of the last gateway request in the run.',
  run_duration_s COMMENT 'Seconds between run_start_time and run_end_time (wall clock, includes idle time).',
  step_count COMMENT 'Gateway usage rows in the run (session proxy: one usage row = one step; request_id is not unique in system.ai_gateway.usage).',
  model_call_count COMMENT 'Gateway model calls in the run (equals step_count for session_proxy).',
  tool_call_count COMMENT 'Tool calls in the run. NULL for session_proxy: system.ai_gateway.usage does not report tool calls; filled from OTel spans later.',
  retry_count COMMENT 'Extra routing attempts beyond the first per request (routing_information.attempts), summed over the run.',
  error_count COMMENT 'Requests with status_code >= 400.',
  run_status COMMENT 'success (0 errors), partial_error (some errors), failed (all requests errored).',
  model_count COMMENT 'Distinct destination models called in the run.',
  models COMMENT 'Sorted distinct destination models called (system.ai names, passed through).',
  input_tokens COMMENT 'Sum of input_tokens (built-in name).',
  output_tokens COMMENT 'Sum of output_tokens (built-in name).',
  total_tokens COMMENT 'Sum of total_tokens (built-in name).',
  cache_read_input_tokens COMMENT 'Sum of token_details.cache_read_input_tokens.',
  reasoning_tokens COMMENT 'Sum of output_reasoning_tokens; NULL when the provider reports none in the run (never 0 as a stand-in).',
  priced_requests COMMENT 'Requests whose endpoint-day has FOUNDATION_MODEL TOKEN list-price cost in tokenomics_showback_v.',
  list_cost_usd COMMENT 'List-price USD: per request total_tokens x endpoint-day rate (Allocated + Unallocated showback cost / tokens, CFO-CHARGEBACK-POLICY). Unpriced requests add 0. List price, not negotiated.'
)
COMMENT 'Lakelink Mobile AI Tokenomics Hub: one row per agent run. Grain: run_key x run_source. v1 is a SESSION PROXY, not a trace: system.ai_gateway.usage rows grouped by session_metadata.client_session_id + client_subagent_id (no populated OTel spans yet, X-HUMAN-TRACE-TABLE). Source: system.ai_gateway.usage (one usage row = one step; same PR-1/PR-2 masks as tokenomics_gateway_usage_v) + tokenomics_showback_v list-price rates, this workspace only. Window: run_window W30 = [2026-11-04, 2026-12-04) UTC and LIVE from 2026-12-04; claim_label PROXY. Privacy: PR-1 run_as_key, PR-5 run_key, no raw session ids, ip, url or user agent. KPI thresholds (runaway, retry storm) live in tokenomics_agent_run_metrics, not here. Owner @data-engineer (X1-DE-AGENT-RUN-VIEW). [telco_project=tokenomics_governance_hub]'
AS
WITH rate AS (
  -- DOUBLE on purpose: decimal(38,6) division rounds a ~1e-7 USD/token rate to 0
  SELECT usage_date, billed_endpoint, CAST(sum(cost_usd) AS DOUBLE) / nullif(CAST(sum(total_tokens) AS DOUBLE), 0) AS usd_per_token
  FROM cdm_tmforum.tokenomics.tokenomics_showback_v
  WHERE bucket IN ('Allocated', 'Unallocated') AND usage_type = 'TOKEN'
  GROUP BY ALL),
req AS (
  SELECT u.session_metadata.client_session_id AS sid, u.session_metadata.client_subagent_id AS sub,
         u.session_metadata.coding_agent AS coding_agent, u.session_metadata.surface AS surface,
         u.event_time, to_date(u.event_time) AS event_date,
         CASE WHEN u.endpoint_name LIKE 'system.ai.%' THEN replace(u.destination_name, 'system.ai.', '')
              ELSE cdm_tmforum.tokenomics.tokenomics_alias_endpoint(u.endpoint_name, u.destination_model) END AS billed_endpoint,
         u.destination_model,
         cdm_tmforum.tokenomics.tokenomics_mask_requester(u.requester, u.requester_type) AS requester_key,
         u.requester_type,
         u.status_code >= 400 AS is_error,
         u.input_tokens, u.output_tokens, u.total_tokens,
         u.token_details.cache_read_input_tokens AS cache_read_input_tokens,
         u.token_details.output_reasoning_tokens AS output_reasoning_tokens,
         greatest(coalesce(size(u.routing_information.attempts), 0) - 1, 0) AS retries
  FROM system.ai_gateway.usage u
  WHERE u.workspace_id = '7474656585748611' AND u.session_metadata.client_session_id IS NOT NULL),
req_priced AS (
  SELECT q.*, r.usd_per_token FROM req q
  LEFT JOIN rate r ON r.usage_date = q.event_date AND r.billed_endpoint = q.billed_endpoint)
SELECT
  substr(sha2(concat('lakelink-mobile-tokenomics-v1:run:', sid, ':', coalesce(sub, '')), 256), 1, 16),
  'session_proxy',
  'PROXY',
  CASE WHEN min(event_time) < TIMESTAMP'2026-11-04 00:00:00' THEN 'PRE_W30'
       WHEN min(event_time) < TIMESTAMP'2026-12-04 00:00:00' THEN 'W30' ELSE 'LIVE' END,
  sub IS NOT NULL,
  max(coding_agent),
  mode(surface),
  max(requester_key),
  CASE max(requester_type) WHEN 'USER' THEN 'user' WHEN 'SERVICE_PRINCIPAL' THEN 'service_principal' ELSE 'unknown' END,
  max(requester_type) = 'USER',
  min(event_time),
  max(event_time),
  CAST(unix_timestamp(max(event_time)) - unix_timestamp(min(event_time)) AS BIGINT),
  count(*),
  count(*),
  CAST(NULL AS BIGINT),
  CAST(sum(retries) AS BIGINT),
  count_if(is_error),
  CASE WHEN count_if(is_error) = 0 THEN 'success' WHEN count_if(is_error) = count(*) THEN 'failed' ELSE 'partial_error' END,
  CAST(count(DISTINCT destination_model) AS BIGINT),
  array_sort(collect_set(destination_model)),
  sum(input_tokens),
  sum(output_tokens),
  sum(total_tokens),
  sum(cache_read_input_tokens),
  sum(output_reasoning_tokens),
  count_if(usd_per_token IS NOT NULL),
  CAST(sum(coalesce(total_tokens, 0) * coalesce(usd_per_token, 0)) AS DECIMAL(38,6))
FROM req_priced
GROUP BY sid, sub;

ALTER VIEW cdm_tmforum.tokenomics.tokenomics_agent_run_v SET TAGS ('telco_project'='tokenomics_governance_hub','tokenomics_layer'='telemetry_view');
ALTER VIEW cdm_tmforum.tokenomics.tokenomics_agent_run_v ALTER COLUMN run_key SET TAGS ('tokenomics_pii'='masked');
ALTER VIEW cdm_tmforum.tokenomics.tokenomics_agent_run_v ALTER COLUMN run_as_key SET TAGS ('tokenomics_pii'='masked');
