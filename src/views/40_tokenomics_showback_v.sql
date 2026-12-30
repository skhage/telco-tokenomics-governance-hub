-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-28 by @data-engineer (S1-DE-VIEW-DDL-MARKER); object owner @data-engineer.
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').
-- Change the body with ALTER VIEW ... AS, then re-apply column comments (ALTER VIEW AS drops them; restored 2026-12-28).

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_showback_v (
  usage_date COMMENT 'UTC date of event_time, for daily rollups.',
  billed_endpoint COMMENT 'Endpoint name the request or billing line is shown under, aliased per PR-2 (Lakelink Mobile model services keep their cdm_tmforum.tokenomics.lakelink-* name; other customers\' endpoints are aliased). (no billing key) when the gateway row has no endpoint.',
  bucket COMMENT 'Showback bucket: Allocated (priced TOKEN cost with an owner), Unallocated (priced, no owner), Unattributed (FM TOKEN billing with no matching gateway tokens that day), Unpriced (gateway tokens with no TOKEN billing line), Billed as compute time (gateway tokens on an endpoint-day billed as COMPUTE_TIME), Compute time (own line) (COMPUTE_TIME billing, disclosed per D-CT-DISCLOSED-LINE), Other FM usage (other non-TOKEN FM billing).',
  usage_type COMMENT 'Billing usage type for the row: TOKEN for gateway-derived and Unattributed rows; COMPUTE_TIME or another system.billing.usage usage_type for non-TOKEN rows.',
  owner_key COMMENT 'Cost owner: first non-null of request tag lakelink_team/team, service or endpoint tag lakelink_team/team, lakelink_cost_center/cost_center, else the masked requester key (PR-1). For non-TOKEN rows the masked run_as key. NULL on Unattributed rows.',
  attribution_source COMMENT 'How owner_key was found: request_tag, service_tag, masked_requester, masked_run_as (non-TOKEN billing rows) or none.',
  requests COMMENT 'Number of gateway requests in the row (0 for rows that come only from billing).',
  total_tokens COMMENT 'Sum of gateway total_tokens in the row (0 for rows that come only from billing).',
  dbu COMMENT 'Billed DBUs. For priced gateway rows, the endpoint-day TOKEN DBUs split by this row\'s share of tokens; 0 when Unpriced or Billed as compute time; the full billing quantity on billing-only rows.',
  cost_usd COMMENT 'List-price cost in USD (system.billing.list_prices pricing.default), allocated the same way as dbu. Lakelink Mobile model services are priced on the destination foundation model endpoint the call went to (rate_key, CFO-Q-20261226-1). List price, not negotiated price.')
COMMENT 'Foundation Model showback: allocates TOKEN billing to gateway requests by endpoint-day token share. Buckets: Allocated (priced + attributed), Unallocated (priced, no owner), Unattributed (billing with no gateway tokens), Billed as compute time (gateway tokens on endpoint-days billed as COMPUTE_TIME instead of TOKEN; cost_usd = 0 here, actual cost in Compute time own line bucket), Unpriced (no TOKEN or COMPUTE_TIME billing match), Compute time (own line) (COMPUTE_TIME billing rows). Lakelink Mobile, W30 canonical window. [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS WITH fm AS (
  SELECT b.usage_date,
         ${catalog}.${schema}.tokenomics_alias_endpoint(b.usage_metadata.endpoint_name, CAST(NULL AS STRING)) AS billed_endpoint,
         b.usage_type,
         ${catalog}.${schema}.tokenomics_mask_requester(b.identity_metadata.run_as, CASE WHEN b.identity_metadata.run_as LIKE '%@%' THEN 'USER' ELSE 'SERVICE_PRINCIPAL' END) AS run_as_key,
         sum(b.usage_quantity) AS dbu,
         sum(b.usage_quantity * CAST(p.pricing.default AS DECIMAL(38,10))) AS cost_usd
  FROM system.billing.usage b
  LEFT JOIN system.billing.list_prices p
    ON p.sku_name = b.sku_name AND p.cloud = b.cloud AND p.usage_unit = b.usage_unit
   AND b.usage_end_time >= p.price_start_time
   AND (p.price_end_time IS NULL OR b.usage_end_time < p.price_end_time)
  WHERE b.workspace_id = '${workspace_id}'
    AND b.billing_origin_product IN ('MODEL_SERVING','AI_GATEWAY')
    AND b.product_features.serving_type = 'FOUNDATION_MODEL'
  GROUP BY ALL),
fm_token AS (SELECT usage_date, billed_endpoint, sum(cost_usd) AS cost_usd, sum(dbu) AS dbu FROM fm WHERE usage_type = 'TOKEN' GROUP BY ALL),
fm_compute AS (SELECT DISTINCT usage_date, billed_endpoint FROM fm WHERE usage_type = 'COMPUTE_TIME'),
gw AS (
  SELECT event_date AS usage_date,
         COALESCE(billed_endpoint, '(no billing key)') AS billed_endpoint,
         -- rate_key: Lakelink Mobile model services bill TOKEN usage on the destination FM endpoint (CFO-Q-20261226-1)
         CASE WHEN billed_endpoint LIKE '${catalog}.${schema}.%' AND destination_model IS NOT NULL THEN
           CASE destination_model WHEN 'llama_v3_3_70b_instruct' THEN 'databricks-meta-llama-3-3-70b-instruct'
                                  WHEN 'meta_llama_v3_1_8b_instruct' THEN 'databricks-meta-llama-3-1-8b-instruct'
                                  WHEN 'gpt-5-1' THEN 'databricks-gpt-5-1'
                                  WHEN 'gpt-5' THEN 'databricks-gpt-5'
                                  ELSE billed_endpoint END
         ELSE COALESCE(billed_endpoint, '(no billing key)') END AS rate_key,
         COALESCE(request_tags['lakelink_team'], request_tags['team'],
                  service_tags['lakelink_team'], service_tags['team'],
                  endpoint_tags['lakelink_team'], endpoint_tags['team'],
                  service_tags['lakelink_cost_center'], service_tags['cost_center'],
                  endpoint_tags['lakelink_cost_center'], endpoint_tags['cost_center'],
                  requester_key) AS owner_key,
         CASE WHEN COALESCE(request_tags['lakelink_team'], request_tags['team']) IS NOT NULL THEN 'request_tag'
              WHEN COALESCE(service_tags['lakelink_team'], service_tags['team'],
                            endpoint_tags['lakelink_team'], endpoint_tags['team'],
                            service_tags['lakelink_cost_center'], service_tags['cost_center'],
                            endpoint_tags['lakelink_cost_center'], endpoint_tags['cost_center']) IS NOT NULL THEN 'service_tag'
              WHEN requester_key IS NOT NULL THEN 'masked_requester' ELSE 'none' END AS attribution_source,
         count(*) AS requests, sum(COALESCE(total_tokens,0)) AS total_tokens
  FROM ${catalog}.${schema}.tokenomics_gateway_usage_v
  GROUP BY ALL),
gw_day AS (SELECT usage_date, rate_key, sum(total_tokens) AS ep_tokens FROM gw GROUP BY ALL),
priced AS (
  SELECT g.*, t.cost_usd AS ep_cost, t.dbu AS ep_dbu, d.ep_tokens,
         (t.billed_endpoint IS NOT NULL AND d.ep_tokens > 0) AS is_priced
  FROM gw g JOIN gw_day d ON g.usage_date = d.usage_date AND g.rate_key = d.rate_key
  LEFT JOIN fm_token t ON g.usage_date = t.usage_date AND g.rate_key = t.billed_endpoint)
SELECT p.usage_date, p.billed_endpoint,
       CASE WHEN NOT p.is_priced AND fc.billed_endpoint IS NOT NULL THEN 'Billed as compute time'
            WHEN NOT p.is_priced THEN 'Unpriced'
            WHEN p.attribution_source = 'none' THEN 'Unallocated'
            ELSE 'Allocated' END AS bucket,
       'TOKEN' AS usage_type, p.owner_key, p.attribution_source, p.requests, p.total_tokens,
       CAST(CASE WHEN p.is_priced THEN p.ep_dbu * p.total_tokens / p.ep_tokens ELSE 0 END AS DECIMAL(38,6)) AS dbu,
       CAST(CASE WHEN p.is_priced THEN p.ep_cost * p.total_tokens / p.ep_tokens ELSE 0 END AS DECIMAL(38,6)) AS cost_usd
FROM priced p
LEFT JOIN fm_compute fc ON p.usage_date = fc.usage_date AND p.rate_key = fc.billed_endpoint
UNION ALL
SELECT t.usage_date, t.billed_endpoint, 'Unattributed', 'TOKEN', CAST(NULL AS STRING), 'none', 0, 0,
       CAST(t.dbu AS DECIMAL(38,6)), CAST(t.cost_usd AS DECIMAL(38,6))
FROM fm_token t LEFT JOIN gw_day d ON t.usage_date = d.usage_date AND t.billed_endpoint = d.rate_key
WHERE COALESCE(d.ep_tokens, 0) = 0
UNION ALL
SELECT usage_date, billed_endpoint,
       CASE WHEN usage_type = 'COMPUTE_TIME' THEN 'Compute time (own line)' ELSE 'Other FM usage' END,
       usage_type, run_as_key, CASE WHEN run_as_key IS NULL THEN 'none' ELSE 'masked_run_as' END, 0, 0,
       CAST(dbu AS DECIMAL(38,6)), CAST(cost_usd AS DECIMAL(38,6))
FROM fm WHERE usage_type <> 'TOKEN';
