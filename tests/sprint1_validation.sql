-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Sprint 1 validation SQL (@qa, S0-QA-TEST-PLAN). Reused by S1-QA-EXIT.
-- Source of truth: real Unity Gateway usage (system.ai_gateway.usage), no synthetic data (directive #10).
-- Fixed window W30 (D-BOOTH-WINDOW): event_time [2026-11-04, 2026-12-04) UTC; billing usage_date same bounds.
-- Canonical W30 tie-outs are in section T6 (S1-QA-W30-TIEOUT, added 2026-12-08).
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
  WHERE in_booth_window_w30),  -- spend_metrics date dimension is activity_date (no event_date)
raw AS (
  SELECT sum(total_tokens) AS tok, count(*) AS req
  FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
  WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04')
SELECT mv.tok - raw.tok AS d_tokens, mv.req - raw.req AS d_requests FROM mv, raw;

-- T3b tokenomics_spend_metrics: total AI spend (list cost). EXPECT abs diff < 0.01
WITH mv AS (
  SELECT MEASURE(total_ai_spend_usd) AS usd FROM cdm_tmforum.tokenomics.tokenomics_spend_metrics
  WHERE in_booth_window_w30),
raw AS (  -- KPI-TOTAL-AI-SPEND scope = FOUNDATION_MODEL (TOKEN + COMPUTE_TIME) = 5115.42 on W30
  SELECT sum(list_cost_usd) AS usd FROM cdm_tmforum.tokenomics.tokenomics_endpoint_daily_cost_v
  WHERE usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04' AND serving_type = 'FOUNDATION_MODEL')
SELECT mv.usd, raw.usd, mv.usd - raw.usd AS diff FROM mv, raw;

-- T3c frontier share of requests / tokens (ratio measures must be re-aggregated, not summed).
-- Booth figure (D-SCALE-CLAIMS amended 2026-12-07): 10.57% of MODEL requests (56,205 / 531,666, excl. MCP tool calls)
-- and 72.5% of tokens. The 9.2% all-rows share is retired from booth surfaces.
SELECT MEASURE(frontier_share_model_requests) AS mv_model_req_share, MEASURE(frontier_share_requests) AS mv_all_rows_share_retired,
       MEASURE(frontier_share_tokens) AS mv_tok_share
FROM cdm_tmforum.tokenomics.tokenomics_spend_metrics
WHERE in_booth_window_w30;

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
--   balance = retired - 2 * created, scope notebook + app only (QA-LEDGER-VIEW-SCOPE).
--   2026-12-08: created 1 (app lakelink-mobile-ai-hub), retired 0, balance -2. Clears when S3-CEO-APP-RETIRE
--   (human-gated) removes lakelink-ra-review and agent-revenue-assurance-demo and logs 2 'removed' rows.
--   2026-12-13 (@qa, CFO-Q-20261208-3 run): created 1, retired 2 (ledger ids 7, 8), balance 0. PASS.
--   Also check: every notebook/app in the project folder and in /api/2.0/apps owned by the project has a 'created' row.

-- =====================================================================
-- T6 W30 CANONICAL TIE-OUT (D-BOOTH-WINDOW, S1-QA-W30-TIEOUT). Every value must match exactly.
-- Expected: 609,922 requests; 8,770,949,605 tokens; 47 endpoints; 39 destination models;
--           error 1.33% (status_code >= 400); FM spend $5,115.42; all-serving spend $8,734.12.
-- =====================================================================

-- T6a usage: raw system.ai_gateway.usage (workspace-scoped) vs masked view. EXPECT both rows equal the expected values
SELECT 'raw' AS src, count(*) AS req, sum(total_tokens) AS tok, count(DISTINCT endpoint_name) AS endpoints,
       count(DISTINCT destination_model) AS models, round(100 * count_if(status_code >= 400) / count(*), 2) AS err_pct
FROM system.ai_gateway.usage
WHERE workspace_id = '7474656585748611'
  AND event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00'
UNION ALL
SELECT 'view', count(*), sum(total_tokens), count(DISTINCT endpoint_name), count(DISTINCT destination_model),
       round(100 * count_if(status_code >= 400) / count(*), 2)
FROM cdm_tmforum.tokenomics.tokenomics_gateway_usage_v
WHERE event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00';

-- T6b spend by serving_type, view vs raw billing x list_prices. EXPECT FOUNDATION_MODEL 5115.42, MODEL 2582.91,
-- GPU_MODEL 1024.87, FEATURE 6.11, NULL (label: AI_GATEWAY NETWORK_BYTE) 4.81; total 8734.12; diff 0 on every row
WITH v AS (
  SELECT coalesce(serving_type, 'AI_GATEWAY NETWORK_BYTE') AS st, round(sum(list_cost_usd), 2) AS usd
  FROM cdm_tmforum.tokenomics.tokenomics_endpoint_daily_cost_v
  WHERE usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04' GROUP BY 1),
r AS (
  SELECT coalesce(u.product_features.serving_type, 'AI_GATEWAY NETWORK_BYTE') AS st,
         round(sum(u.usage_quantity * p.pricing.effective_list.default), 2) AS usd
  FROM system.billing.usage u
  JOIN system.billing.list_prices p
    ON u.sku_name = p.sku_name AND u.cloud = p.cloud AND u.usage_unit = p.usage_unit
   AND u.usage_end_time >= p.price_start_time AND (p.price_end_time IS NULL OR u.usage_end_time < p.price_end_time)
  WHERE u.workspace_id = '7474656585748611' AND u.billing_origin_product IN ('MODEL_SERVING', 'AI_GATEWAY')
    AND u.usage_date >= DATE'2026-11-04' AND u.usage_date < DATE'2026-12-04' GROUP BY 1)
SELECT coalesce(v.st, r.st) AS serving_type, r.usd AS raw_usd, v.usd AS view_usd, v.usd - r.usd AS diff
FROM v FULL OUTER JOIN r ON v.st = r.st ORDER BY raw_usd DESC;

-- T6c metric views vs raw on W30. EXPECT req 609922, tok 8770949605, total_ai 5115.42 (FOUNDATION_MODEL, TOKEN + COMPUTE_TIME),
-- fm_token 3174.40 (TOKEN only), all_serving 8734.12, model_req 531666, mcp 78222, frontier model-request share 0.1057,
-- frontier token share 0.7254, quality error_rate 0.0133
SELECT MEASURE(request_count) AS req, MEASURE(total_tokens) AS tok, MEASURE(total_ai_spend_usd) AS total_ai_usd,
       MEASURE(fm_token_spend_usd) AS fm_token_usd, MEASURE(all_serving_spend_usd) AS all_serving_usd,
       MEASURE(model_request_count) AS model_req, MEASURE(mcp_tool_call_count) AS mcp_calls,
       round(MEASURE(frontier_share_model_requests), 4) AS frontier_model_req_share,
       round(MEASURE(frontier_share_tokens), 4) AS frontier_tok_share
FROM cdm_tmforum.tokenomics.tokenomics_spend_metrics
WHERE in_booth_window_w30;

SELECT MEASURE(gateway_request_count) AS req, round(MEASURE(error_rate), 4) AS error_rate
FROM cdm_tmforum.tokenomics.tokenomics_model_quality_metrics
WHERE event_date >= DATE'2026-11-04' AND event_date < DATE'2026-12-04';

-- T6d NO UNFILTERED SCOPE (D-BOOTH-WINDOW caution: account-wide W30 = 17.07M requests; never shown).
-- (1) every project view that reads system.ai_gateway.usage or system.billing.usage also filters workspace_id. EXPECT 0 rows
SELECT table_name
FROM cdm_tmforum.information_schema.views
WHERE table_schema IN ('tokenomics', 'shared_inference', 'common')
  AND (lower(view_definition) LIKE '%system.ai_gateway.usage%' OR lower(view_definition) LIKE '%system.billing.usage%')
  AND lower(view_definition) NOT LIKE '%workspace_id%';
-- (2) metric views, dashboard datasets and Genie tables must read only the workspace-scoped views
--     (tokenomics_gateway_usage_v, tokenomics_endpoint_daily_cost_v), never system.ai_gateway.usage / system.billing.usage.
--     Check with DESCRIBE TABLE EXTENDED <mv> AS JSON (view_text source), GET /api/2.0/lakeview/dashboards/<id>
--     (serialized_dashboard datasets) and GET /api/2.0/genie/spaces/<id>?include_serialized_space=true. EXPECT 0 raw references
--     outside comments/instructions.
-- (3) no booth figure equals the account-wide count. EXPECT 17,069,291 here and nowhere on a surface
SELECT count(*) AS account_wide_w30_requests_never_show
FROM system.ai_gateway.usage
WHERE event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00';

-- =====================================================================
-- T7 FROZEN W30 SNAPSHOT vs RAW (CFO-Q-20261208-3, added 2026-12-13 by @qa).
-- The metric views read the frozen snapshots tokenomics_w30_usage_agg and
-- tokenomics_w30_endpoint_cost_daily (D-MV-W30-ONLY). T6 checks the live views, not the snapshots.
-- Billing rows can arrive late or be corrected after the snapshot, so T7 re-checks the snapshots
-- against raw system tables on every QA sweep. Tolerance: counts and tokens exact; USD abs diff <= 0.01.
-- MISMATCH PROTOCOL: (1) @qa sets the dependent exit task to blocked and files a re-snapshot task to
--   @data-engineer (owner of the snapshot tables) plus a @pm decision task, because a re-snapshot needs a
--   new @pm W30 decision (table comments: 'Re-snapshot only on a new @pm W30 decision').
--   (2) After the re-snapshot, every booth tile, Genie answer and app figure is re-measured under
--   D-BOOTH-WINDOW and D-SCALE-CLAIMS, and @qa re-runs T3, T6 and T7 before the exit task can pass.
-- =====================================================================

-- T7a usage snapshot vs raw system.ai_gateway.usage. EXPECT every d_* = 0
-- 2026-12-13 result: req 609,922; tokens 8,770,949,605; all d_* = 0. PASS.
WITH raw AS (
  SELECT count(*) AS req, sum(total_tokens) AS tok, sum(input_tokens) AS i, sum(output_tokens) AS o,
         sum(token_details.cache_read_input_tokens) AS cr, count_if(status_code >= 400) AS err
  FROM system.ai_gateway.usage
  WHERE workspace_id = '7474656585748611'
    AND event_time >= TIMESTAMP'2026-11-04 00:00:00' AND event_time < TIMESTAMP'2026-12-04 00:00:00'),
s AS (
  SELECT sum(request_count) AS req, sum(total_tokens) AS tok, sum(input_tokens) AS i, sum(output_tokens) AS o,
         sum(cache_read_input_tokens) AS cr, sum(CASE WHEN is_error THEN request_count ELSE 0 END) AS err
  FROM cdm_tmforum.tokenomics.tokenomics_w30_usage_agg)
SELECT raw.req AS raw_req, s.req - raw.req AS d_req, s.tok - raw.tok AS d_tokens, s.i - raw.i AS d_in,
       s.o - raw.o AS d_out, s.cr - raw.cr AS d_cache_read, s.err - raw.err AS d_errors
FROM raw, s;

-- T7b billing snapshot vs raw system.billing.usage x list_prices, by serving_type x usage_type.
-- EXPECT abs(d_usd) <= 0.01 and d_qty = 0 on every row, and no row only on one side.
-- 2026-12-13 result: FM TOKEN 3174.40, MODEL 2582.91, FM COMPUTE_TIME 1941.03, GPU_MODEL 1024.87,
-- FEATURE 6.11, NETWORK_BYTE 4.81; total 8734.12; every d_usd = 0.000000, every d_qty = 0. PASS.
WITH s AS (
  SELECT coalesce(serving_type, 'AI_GATEWAY NETWORK_BYTE') AS st, coalesce(usage_type, '-') AS ut,
         sum(list_cost_usd) AS usd, sum(usage_quantity) AS qty
  FROM cdm_tmforum.tokenomics.tokenomics_w30_endpoint_cost_daily GROUP BY 1, 2),
r AS (
  SELECT coalesce(u.product_features.serving_type, 'AI_GATEWAY NETWORK_BYTE') AS st, coalesce(u.usage_type, '-') AS ut,
         sum(u.usage_quantity * p.pricing.effective_list.default) AS usd, sum(u.usage_quantity) AS qty
  FROM system.billing.usage u
  JOIN system.billing.list_prices p
    ON u.sku_name = p.sku_name AND u.cloud = p.cloud AND u.usage_unit = p.usage_unit
   AND u.usage_end_time >= p.price_start_time AND (p.price_end_time IS NULL OR u.usage_end_time < p.price_end_time)
  WHERE u.workspace_id = '7474656585748611' AND u.billing_origin_product IN ('MODEL_SERVING', 'AI_GATEWAY')
    AND u.usage_date >= DATE'2026-11-04' AND u.usage_date < DATE'2026-12-04' GROUP BY 1, 2)
SELECT coalesce(s.st, r.st) AS serving_type, coalesce(s.ut, r.ut) AS usage_type,
       round(r.usd, 2) AS raw_usd, round(s.usd, 2) AS snap_usd, round(s.usd - r.usd, 6) AS d_usd, s.qty - r.qty AS d_qty,
       CASE WHEN s.st IS NULL OR r.st IS NULL OR abs(s.usd - r.usd) > 0.01 OR s.qty <> r.qty THEN 'FAIL' ELSE 'PASS' END AS result
FROM s FULL OUTER JOIN r ON s.st = r.st AND s.ut = r.ut
ORDER BY raw_usd DESC;
