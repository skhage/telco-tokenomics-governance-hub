-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-30 by @data-engineer (DP-DE-LABEL-FIXES-20261230 / CFO-Q-20261229-3); object owner @data-engineer.
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_model_empowerment_v (
  query_name COMMENT 'Unity Gateway query name (system.ai.<model>).',
  model_id COMMENT 'Model id without the system.ai prefix.',
  display_name COMMENT 'Display name from the models API; matches destination_model in tokenomics_model_catalog_v.',
  model_display_name COMMENT 'Display name for the model from cdm_tmforum.tokenomics.tokenomics_callable_model_catalog.display_name (models API), vendor prefix removed; fallback when the models API returns the raw query name (system.ai.<slug>): strip system.ai., turn a single-digit dash single-digit pair into a version dot (3-7 -> 3.7, not qwen35-4b), replace - and _ with spaces, initcap; NULL -> Unknown model. Booth surfaces show this, not display_name. Standard D-LABEL-DIM-STANDARD.',
  provider COMMENT 'Model provider; "(open weight)" marks open-weight families (heuristic).',
  model_family COMMENT 'Model family (Claude, GPT, Gemini, Llama, ...).',
  is_open_weight COMMENT 'TRUE for open-weight families (heuristic).',
  size_class COMMENT 'frontier, mid, small or embedding (heuristic from name tokens).',
  primary_use_case COMMENT 'Suggested primary use case derived from size_class and capabilities.',
  lakelink_tier COMMENT 'Lakelink Mobile demo tier when exposed: frontier, open or telco (WirelessGPT).',
  is_telco_specific COMMENT 'TRUE only for the base model behind the lakelink-telco (WirelessGPT) service.',
  is_exposed_by_lakelink_mobile COMMENT 'TRUE when at least one Lakelink Mobile model service routes to this model.',
  lakelink_services COMMENT 'Lakelink Mobile model services routing to this model (primary or fallback).',
  supports_function_calling COMMENT 'Capability flag from the models API.',
  supports_reasoning COMMENT 'Capability flag from the models API.',
  supports_image_input COMMENT 'Capability flag from the models API.',
  supports_long_context COMMENT 'Capability flag from the models API.',
  requests_30d COMMENT 'Real Unity Gateway requests in the last 30 days (tokenomics_model_catalog_v, matched on display name, model id or legacy alias).',
  total_tokens_30d COMMENT 'Real Unity Gateway tokens in the last 30 days.',
  is_used_30d COMMENT 'TRUE when the model had at least one request in the last 30 days.',
  snapshot_ts COMMENT 'UTC time the snapshot was taken.')
COMMENT 'Lakelink Mobile empowerment view (S1-MODEL-CATALOG): callable model catalog joined to Lakelink Mobile service exposure and last-30-day real Unity Gateway traffic (tokenomics_model_catalog_v, matched on display_name, model_id or a fixed legacy FMAPI alias list of 5 pairs). Answers: how many models can Lakelink Mobile teams call through one governed gateway, by family, size and use case, and which ones are in use (requests_30d, total_tokens_30d, is_used_30d). Feeds KPI-CALLABLE-MODELS. No synthetic data. [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS WITH alias AS (
  SELECT model_id, display_name AS name_key FROM ${catalog}.${schema}.tokenomics_callable_model_catalog
  UNION SELECT model_id, model_id FROM ${catalog}.${schema}.tokenomics_callable_model_catalog
  UNION SELECT * FROM VALUES ('gpt-5','databricks-gpt-5'),('meta-llama-3-3-70b-instruct','llama_v3_3_70b_instruct'),
     ('meta-llama-3-1-8b-instruct','meta_llama_v3_1_8b_instruct'),('gte-large-en','gte_large_en_v1_5'),('bge-large-en','bge_large_en_v1_5') AS a(model_id,name_key)),
u AS (SELECT a.model_id, SUM(t.requests_30d) requests_30d, SUM(t.total_tokens_30d) total_tokens_30d
  FROM ${catalog}.${schema}.tokenomics_model_catalog_v t JOIN alias a ON a.name_key = t.destination_model GROUP BY a.model_id)
SELECT c.query_name, c.model_id, c.display_name,
  CASE
    WHEN c.display_name IS NULL THEN 'Unknown model'
    WHEN c.display_name RLIKE '^system\\.ai\\.' THEN initcap(trim(regexp_replace(regexp_replace(regexp_replace(c.display_name, '^system\\.ai\\.', ''), '(?<![0-9])([0-9])-(?=[0-9]([-_]|$))', '$1.'), '[-_]+', ' ')))
    ELSE regexp_replace(c.display_name, '^(Meta|Databricks|OpenAI|Anthropic|Google|Mistral) ', '')
  END AS model_display_name,
  c.provider, c.model_family, c.is_open_weight, c.size_class, c.primary_use_case,
  c.lakelink_tier, c.is_telco_specific, c.is_exposed_by_lakelink_mobile, c.lakelink_services,
  c.supports_function_calling, c.supports_reasoning, c.supports_image_input, c.supports_long_context,
  COALESCE(u.requests_30d,0) AS requests_30d, COALESCE(u.total_tokens_30d,0) AS total_tokens_30d,
  COALESCE(u.requests_30d,0) > 0 AS is_used_30d, c.snapshot_ts
FROM ${catalog}.${schema}.tokenomics_callable_model_catalog c LEFT JOIN u ON u.model_id = c.model_id;
