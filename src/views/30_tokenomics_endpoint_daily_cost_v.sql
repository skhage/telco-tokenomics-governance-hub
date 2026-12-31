-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-04 by @devops (S1-DEVOPS-BUNDLE-SQL); object owner @data-engineer (S1-USAGE-VIEWS).
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_endpoint_daily_cost_v (
  usage_date COMMENT 'Billing usage date (UTC).',
  billed_endpoint COMMENT 'Serving endpoint name from billing usage_metadata, aliased per PR-2; joins tokenomics_gateway_usage_v.billed_endpoint.',
  serving_type COMMENT 'product_features.serving_type (FOUNDATION_MODEL, MODEL, GPU_MODEL, FEATURE) or NULL for AI_GATEWAY.',
  billing_origin_product COMMENT 'MODEL_SERVING or AI_GATEWAY.',
  usage_type COMMENT 'TOKEN, COMPUTE_TIME or NETWORK_BYTE.',
  sku_name COMMENT 'Billing SKU.',
  usage_unit COMMENT 'Unit of usage_quantity (DBU).',
  usage_quantity COMMENT 'Summed billed quantity for the day.',
  list_price_usd COMMENT 'List price per unit (system.billing.list_prices pricing.default) effective on the usage date.',
  list_cost_usd COMMENT 'usage_quantity x list_price_usd. List price, not negotiated price.')
COMMENT 'Lakelink Mobile Tokenomics Hub: daily list-price cost per serving endpoint from built-in system.billing.usage x system.billing.list_prices, workspace ${workspace_id}, products MODEL_SERVING and AI_GATEWAY. Endpoint names aliased per PR-2; no identities. Real spend only. Owner @data-engineer (S1-USAGE-VIEWS). [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS SELECT
  b.usage_date,
  ${catalog}.${schema}.tokenomics_alias_endpoint(b.usage_metadata.endpoint_name, CAST(NULL AS STRING)) AS billed_endpoint,
  b.product_features.serving_type AS serving_type,
  b.billing_origin_product,
  b.usage_type,
  b.sku_name,
  b.usage_unit,
  sum(b.usage_quantity) AS usage_quantity,
  max(CAST(p.pricing.default AS DECIMAL(38,10))) AS list_price_usd,
  sum(b.usage_quantity * CAST(p.pricing.default AS DECIMAL(38,10))) AS list_cost_usd
FROM system.billing.usage b
LEFT JOIN system.billing.list_prices p
  ON p.sku_name = b.sku_name AND p.cloud = b.cloud AND p.usage_unit = b.usage_unit
 AND b.usage_end_time >= p.price_start_time
 AND (p.price_end_time IS NULL OR b.usage_end_time < p.price_end_time)
WHERE b.workspace_id = '${workspace_id}'
  AND b.billing_origin_product IN ('MODEL_SERVING', 'AI_GATEWAY')
GROUP BY ALL;
