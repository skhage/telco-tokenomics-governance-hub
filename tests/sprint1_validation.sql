-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Sprint 1 validation SQL (@qa, S0-QA-TEST-PLAN). Reused by S1-QA-EXIT.
-- Source of truth: real Unity Gateway usage (system.ai_gateway.usage), no synthetic data (directive #10).
-- Fixed window for reproducible figures (D-SCALE-CLAIMS): event_time [2026-11-04, 2026-12-04) UTC.
-- Workspace filter: workspace_id = '7474656585748611'.
-- Pass rule: every check marked EXPECT 0 must return 0; tie-out diffs must be 0.

-- =====================================================================
-- T1 PRIVACY: masked views hide real identities (privacy_rules.md PR-1..PR-6)
-- =====================================================================

-- T1a PR-1: no email in requester_key. EXPECT 0
SELECT count(*) AS email_leaks
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE requester_key LIKE '%@%';

-- T1b PR-2: every endpoint name is allowlisted or aliased. EXPECT 0
SELECT count(DISTINCT endpoint_name) AS alias_leaks
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE NOT (endpoint_name LIKE 'system.ai.%'
        OR endpoint_name LIKE 'databricks-%'
        OR endpoint_name LIKE 'cdm_tmforum.tokenomics.%'
        OR lower(endpoint_name) LIKE 'lakelink%'
        OR endpoint_name LIKE 'Partner workload - %');

-- T1c PR-1/PR-2: no email inside routing_attempts destinations. EXPECT 0
SELECT count(*) AS routing_email_leaks
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE exists(routing_attempts, a -> a.destination LIKE '%@%');

-- T1d PR-3: request_tags keys only from the allowlist. EXPECT 0
SELECT count(*) AS bad_request_tag_keys
FROM (SELECT explode(map_keys(request_tags)) AS k FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v)
WHERE k NOT IN ('lakelink_team','lakelink_app','lakelink_use_case','demo');

-- T1e PR-6: endpoint/service tags keep telco_project only. EXPECT 0
SELECT count(*) AS bad_tag_keys
FROM (SELECT explode(map_keys(endpoint_tags)) AS k FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
      UNION ALL
      SELECT explode(map_keys(service_tags)) FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v)
WHERE k <> 'telco_project';

-- T1f PR-4/PR-5: identifying columns dropped from all project views. EXPECT 0
SELECT count(*) AS pr4_columns_present
FROM cdm_tmforum.information_schema.columns
WHERE table_schema = 'tokenomics' AND table_name LIKE 'tokenomics_%_v'
  AND column_name IN ('ip_address','user_agent','url','creator','created_by','requester',
                      'account_id','workspace_id','session_id');

-- T1g PR-1 seller branch: run as a telco-sellers member (not a builder). EXPECT 0 rows
-- where requester_key looks like a builder hash (user-/sp-xxxxxxxx); sellers should see
-- only the group labels 'Lakelink Mobile user' / 'Lakelink Mobile service'.
SELECT requester_key, count(*) AS n
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE requester_key RLIKE '^(user|sp)-[0-9a-f]{8}$'
GROUP BY requester_key;

-- =====================================================================
-- T2 TIE-OUT: masked usage view vs raw system.ai_gateway.usage. EXPECT all d_* = 0
-- =====================================================================
WITH raw AS (
  SELECT count(*) AS req, sum(input_tokens) AS i, sum(output_tokens) AS o,
         sum(token_details.cache_read_input_tokens) AS cr,
         count(DISTINCT endpoint_name) AS ep, count_if(status_code >= 400) AS err
  FROM system.ai_gateway.usage
  WHERE workspace_id = '7474656585748611'
    AND event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00'),
v AS (
  SELECT count(*) AS req, sum(input_tokens) AS i, sum(output_tokens) AS o,
         sum(cache_read_input_tokens) AS cr,
         count(DISTINCT endpoint_name) AS ep, count_if(status_code >= 400) AS err
  FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
  WHERE event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00')
SELECT raw.req, v.req - raw.req AS d_req, v.i - raw.i AS d_in, v.o - raw.o AS d_out,
       v.cr - raw.cr AS d_cache_read, v.ep - raw.ep AS d_endpoints, v.err - raw.err AS d_errors
FROM raw, v;
-- Note: request_id is not unique per row; count requests with count(*).

-- T2b COST VIEW vs raw system.billing.usage (MODEL_SERVING + AI_GATEWAY). EXPECT diff = 0
WITH v AS (
  SELECT sum(usage_quantity) AS q FROM cdm_tmforum.tokenomics.tokenomics_endpoint_daily_cost_v
  WHERE usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04'),
r AS (
  SELECT sum(usage_quantity) AS q FROM system.billing.usage
  WHERE workspace_id = '7474656585748611' AND billing_origin_product IN ('MODEL_SERVING','AI_GATEWAY')
    AND usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04')
SELECT r.q AS raw_qty, v.q AS view_qty, v.q - r.q AS diff FROM r, v;

-- =====================================================================
-- T3 METRIC VIEWS (@doc-sme): MEASURE() must equal raw SQL on the same window.
-- Run once each metric view exists (knowledge_assets uc_full_name). Measure names below
-- are the expected names from the KPI catalog; adjust to the deployed YAML if they differ.
-- =====================================================================

-- T3a tokenomics_spend_metrics: tokens processed + request count. EXPECT diffs = 0
WITH mv AS (
  SELECT MEASURE(total_tokens) AS tok, MEASURE(request_count) AS req
  FROM cdm_tmforum.tokenomics.tokenomics_spend_metrics
  WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04'),
raw AS (
  SELECT sum(total_tokens) AS tok, count(*) AS req
  FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
  WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04')
SELECT mv.tok - raw.tok AS d_tokens, mv.req - raw.req AS d_requests FROM mv, raw;

-- T3b tokenomics_spend_metrics: total AI spend (list cost). EXPECT abs diff < 0.01
WITH mv AS (
  SELECT MEASURE(total_ai_spend_usd) AS usd FROM cdm_tmforum.tokenomics.tokenomics_spend_metrics
  WHERE usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04'),
raw AS (
  SELECT sum(list_cost_usd) AS usd FROM cdm_tmforum.tokenomics.tokenomics_endpoint_daily_cost_v
  WHERE usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04')
SELECT mv.usd, raw.usd, mv.usd - raw.usd AS diff FROM mv, raw;

-- T3c frontier share of requests / tokens (ratio measures must be re-aggregated, not summed).
-- Raw baseline (fixed window): 9.2% of requests, 72.5% of tokens.
SELECT MEASURE(frontier_share_requests) AS mv_req_share, MEASURE(frontier_share_tokens) AS mv_tok_share
FROM cdm_tmforum.tokenomics.tokenomics_spend_metrics
WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04';

-- T3d error rate / latency (tokenomics_model_quality_metrics) vs raw. EXPECT equal to 4 dp
WITH mv AS (
  SELECT MEASURE(error_rate) AS er FROM cdm_tmforum.tokenomics.tokenomics_model_quality_metrics
  WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04'),
raw AS (
  SELECT count_if(is_error) / count(*) AS er FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
  WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04')
SELECT round(mv.er, 4) AS mv_er, round(raw.er, 4) AS raw_er FROM mv, raw;

-- =====================================================================
-- T4 WASTE SIGNALS reproducible from the masked view (D-SCALE-CLAIMS MEASURED figures)
-- Expected (fixed window): 609,922 requests; frontier 9.2% req / 72.5% tokens;
-- error 1.33%; cache-read 95.4% of input tokens.
-- =====================================================================
SELECT count(*) AS req, sum(total_tokens) AS tok,
  round(100 * count_if(destination_model RLIKE '(?i)opus|sonnet|gpt-5|gpt-6|gemini.*pro') / count(*), 1) AS frontier_req_pct,
  round(100 * sum(CASE WHEN destination_model RLIKE '(?i)opus|sonnet|gpt-5|gpt-6|gemini.*pro' THEN total_tokens END) / sum(total_tokens), 1) AS frontier_tok_pct,
  round(100 * count_if(is_error) / count(*), 2) AS err_pct,
  round(100 * sum(cache_read_input_tokens) / sum(input_tokens), 1) AS cache_read_pct
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00';

-- T4b oversized context and retry waste by model.
-- Expected: claude-opus-5-5 ~291.6K tokens/request; Llama 3.3 70B ~877; claude-haiku-5-5 error ~44.6%.
SELECT destination_model, count(*) AS req, round(sum(total_tokens) / count(*)) AS tokens_per_req,
       round(100 * count_if(is_error) / count(*), 1) AS err_pct
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00'
  AND destination_model RLIKE '(?i)opus-5-5|haiku-5-5|llama.*3.?3.*70b'
GROUP BY destination_model ORDER BY req DESC;

-- =====================================================================
-- T5 GOVERNANCE HYGIENE
-- =====================================================================

-- T5a Tagging (directive #5): project objects missing telco_project = tokenomics_governance_hub. EXPECT 0 rows
SELECT t.table_schema, t.table_name
FROM cdm_tmforum.information_schema.tables t
LEFT JOIN cdm_tmforum.information_schema.table_tags g
  ON g.catalog_name = t.table_catalog AND g.schema_name = t.table_schema AND g.table_name = t.table_name
 AND g.tag_name = 'telco_project' AND g.tag_value = 'tokenomics_governance_hub'
WHERE t.table_schema IN ('tokenomics','shared_inference','common') AND g.tag_name IS NULL
ORDER BY 1, 2;

-- T5b No synthetic plan tables left (directive #10). EXPECT 0 rows once S1-RETIRE-PLAN-TABLES is done
SELECT table_schema, table_name
FROM cdm_tmforum.information_schema.tables
WHERE (table_schema = 'tokenomics' AND table_name IN ('inference_requests','cost_allocations','models','teams','model_evaluations','governance_policies'))
   OR (table_schema = 'shared_inference' AND table_name = 'gateway_logs')
   OR (table_schema = 'common' AND table_name = 'org_hierarchy');

-- T5c Lakelink Mobile model service traffic exists (Sprint 1 exit: endpoints respond + logs appear). EXPECT > 0 per service
SELECT endpoint_name, count(*) AS req, max(event_time) AS last_seen
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE lower(endpoint_name) LIKE '%lakelink%'
GROUP BY endpoint_name;

-- T5d asset_ledger balance (Lakebase, run with psycopg, not Spark):
--   SELECT created, retired, balance FROM asset_ledger_balance;   -- EXPECT balance >= 0
