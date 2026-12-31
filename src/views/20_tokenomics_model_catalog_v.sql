-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-04 by @devops (S1-DEVOPS-BUNDLE-SQL); object owner @data-engineer (S1-USAGE-VIEWS).
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_model_catalog_v (
  destination_model COMMENT 'Model name as recorded by Unity Gateway.',
  destination_type COMMENT 'Destination type serving the model.',
  is_system_ai_model COMMENT 'TRUE when the model was reached through a system.ai model service (built-in catalog).',
  api_types COMMENT 'Distinct API types the model was called with.',
  endpoint_count COMMENT 'Distinct (aliased) gateway endpoints/services that routed to this model.',
  first_seen COMMENT 'First request time in this workspace.',
  last_seen COMMENT 'Most recent request time in this workspace.',
  requests_30d COMMENT 'Requests in the last 30 days (by event_time).',
  total_tokens_30d COMMENT 'Total tokens in the last 30 days.',
  avg_tokens_per_request_30d COMMENT 'total_tokens_30d / requests_30d.',
  error_rate_30d COMMENT 'Share of last-30-day requests with status_code >= 400.')
COMMENT 'Lakelink Mobile Tokenomics Hub: model catalog derived from real Unity Gateway traffic (workspace ${workspace_id}) via tokenomics_gateway_usage_v. Replaces the synthetic tokenomics.models seed. Model tier (frontier/open/telco/ML) is owned by @doc-sme in the model-tier KPI definition and is not hard-coded here. Owner @data-engineer (S1-USAGE-VIEWS). [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS SELECT
  destination_model,
  max(destination_type) AS destination_type,
  max(endpoint_name LIKE 'system.ai.%') AS is_system_ai_model,
  array_sort(collect_set(api_type)) AS api_types,
  count(DISTINCT endpoint_name) AS endpoint_count,
  min(event_time) AS first_seen,
  max(event_time) AS last_seen,
  count_if(event_time >= current_timestamp() - INTERVAL 30 DAYS) AS requests_30d,
  sum(CASE WHEN event_time >= current_timestamp() - INTERVAL 30 DAYS THEN total_tokens END) AS total_tokens_30d,
  try_divide(sum(CASE WHEN event_time >= current_timestamp() - INTERVAL 30 DAYS THEN total_tokens END),
             count_if(event_time >= current_timestamp() - INTERVAL 30 DAYS)) AS avg_tokens_per_request_30d,
  try_divide(count_if(is_error AND event_time >= current_timestamp() - INTERVAL 30 DAYS),
             count_if(event_time >= current_timestamp() - INTERVAL 30 DAYS)) AS error_rate_30d
FROM ${catalog}.${schema}.tokenomics_gateway_usage_v
WHERE destination_model IS NOT NULL
GROUP BY destination_model;
