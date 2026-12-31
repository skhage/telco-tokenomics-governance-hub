-- Lakelink Mobile AI Tokenomics and Model Governance Hub
-- Source of truth exported from Unity Catalog on 2026-12-31 by @data-engineer (QA-FIX-GOV-TRANSFORMED-20261214 + DP-DE-OUTCOME-POLICY-ARMS-20261231); object owner @data-engineer.
-- Placeholders: ${catalog}=cdm_tmforum, ${schema}=tokenomics, ${workspace_id}=this workspace (see bundle variables).
-- Tag after create: ALTER VIEW ... SET TAGS ('telco_project' = 'tokenomics_governance_hub').

CREATE OR REPLACE VIEW ${catalog}.${schema}.tokenomics_gov_request_outcomes_v (
  event_date COMMENT 'UTC date of the gateway request (event_time). Booth surfaces filter to W30 = [2026-11-04, 2026-12-04) per D-BOOTH-WINDOW.',
  service_label COMMENT 'Display label for the Unity Gateway service or endpoint (coalesce(service_name, endpoint_name), aliased per PR-2 and mapped by the CASE in this view). Values: Lakelink Mobile services as Frontier service, Open service, WirelessGPT telco service, Task classifier, Default route, Optimized route; system.ai.* and databricks-* model services as the model display name from cdm_tmforum.tokenomics.tokenomics_callable_model_catalog.display_name with vendor prefix removed (fallback: name without prefix, a single-digit dash single-digit pair turned into a version dot, - and _ replaced by spaces, initcap, e.g. Gemini 2.5 Pro, Claude 3.7 Sonnet, and MCP services such as Google Drive); Partner workload - * values pass through unchanged; Unknown service when the gateway logged no name. Booth surfaces show this, not the raw service name. Standard D-LABEL-DIM-STANDARD.',
  requester_type COMMENT 'Requester kind as logged by the gateway (user or service principal). Identity itself is never exposed.',
  auth_mode COMMENT 'Authentication mode logged by the gateway (OAUTH, PAT, or null).',
  governance_outcome COMMENT 'Governance class: POLICY_BLOCKED (service policy decision matching BLOCK|DENY|REJECT|FAIL, checked first) / POLICY_MASKED (decision matching MASK|REDACT|ANONYM|TRANSFORM, e.g. TRANSFORMED from a redact guardrail), PERMISSION_DENIED (401/403), RATE_LIMITED (429), SERVER_ERROR (>=500), CLIENT_ERROR (other 4xx), ALLOWED.',
  outcome_label COMMENT 'Display label for governance_outcome (CASE in this view, same labels as the Command Center gov_outcomes dataset). Values: Allowed, Rate limited, Server error, Client error, Permission denied, Policy blocked, Policy masked, Other (any unmapped code). Booth surfaces show this, not governance_outcome. Standard D-LABEL-DIM-STANDARD.',
  policy_names COMMENT 'Distinct service policy (guardrail) names that evaluated these requests, from service_policy_results.',
  policy_decisions COMMENT 'Distinct raw service policy decisions recorded for these requests.',
  requests COMMENT 'Request rows (count(*); request_id is not unique per row in system.ai_gateway.usage).',
  distinct_requesters COMMENT 'Distinct masked requester keys (PR-1). A count only; no identities.',
  total_tokens COMMENT 'Sum of total tokens on these requests.')
COMMENT 'Lakelink Mobile governance evidence (S3-GOV-QUERY): daily request outcomes from real Unity Gateway traffic. Source: cdm_tmforum.tokenomics.tokenomics_gateway_usage_v (masked view over system.ai_gateway.usage, workspace-scoped). Shows guardrail (service policy) blocks and masks, permission denials and rate limiting. No synthetic data. [telco_project=tokenomics_governance_hub]'
WITH SCHEMA COMPENSATION
AS WITH cat AS (
  SELECT lower(model_id) AS k, max(display_name) AS dn
  FROM ${catalog}.${schema}.tokenomics_callable_model_catalog
  WHERE display_name IS NOT NULL AND NOT display_name RLIKE '^system\\.ai\\.'
  GROUP BY 1),
raw AS (
  SELECT event_date, coalesce(service_name, endpoint_name) AS service_raw,
         requester_type, auth_mode, requester_key, total_tokens, service_policy_results,
         CASE
           WHEN exists(coalesce(service_policy_results, array()), p -> upper(p.decision) RLIKE 'BLOCK|DENY|REJECT|FAIL') THEN 'POLICY_BLOCKED'
           WHEN exists(coalesce(service_policy_results, array()), p -> upper(p.decision) RLIKE 'MASK|REDACT|ANONYM|TRANSFORM') THEN 'POLICY_MASKED'
           WHEN status_code IN (401, 403) THEN 'PERMISSION_DENIED'
           WHEN status_code = 429 THEN 'RATE_LIMITED'
           WHEN status_code >= 500 THEN 'SERVER_ERROR'
           WHEN status_code >= 400 THEN 'CLIENT_ERROR'
           ELSE 'ALLOWED' END AS governance_outcome
  FROM ${catalog}.${schema}.tokenomics_gateway_usage_v),
keyed AS (
  SELECT r.*, lower(regexp_replace(regexp_replace(coalesce(service_raw,''), '^(model|mcp|agent)-services/', ''), '^(cdm_tmforum\\.tokenomics\\.|system\\.ai\\.|databricks-)', '')) AS service_key
  FROM raw r),
base AS (
  SELECT k.event_date,
         CASE
           WHEN k.service_raw IS NULL THEN 'Unknown service'
           WHEN k.service_raw LIKE 'Partner workload - %' OR k.service_raw LIKE 'Partner %' THEN k.service_raw
           WHEN k.service_key = 'lakelink-frontier' THEN 'Frontier service'
           WHEN k.service_key = 'lakelink-open' THEN 'Open service'
           WHEN k.service_key = 'lakelink-telco' THEN 'WirelessGPT telco service'
           WHEN k.service_key = 'lakelink-classifier' THEN 'Task classifier'
           WHEN k.service_key = 'lakelink-default-route' THEN 'Default route'
           WHEN k.service_key = 'lakelink-optimized-route' THEN 'Optimized route'
           WHEN k.service_key LIKE 'lakelink%' THEN 'Lakelink Mobile service'
           WHEN c.dn IS NOT NULL THEN regexp_replace(c.dn, '^(Meta|Databricks|OpenAI|Anthropic|Google|Mistral) ', '')
           ELSE initcap(trim(regexp_replace(regexp_replace(k.service_key, '(?<![0-9])([0-9])-(?=[0-9]([-_]|$))', '$1.'), '[-_]+', ' ')))
         END AS service_label,
         k.requester_type, k.auth_mode, k.requester_key, k.total_tokens, k.service_policy_results, k.governance_outcome
  FROM keyed k LEFT JOIN cat c ON k.service_key = c.k)
SELECT event_date, service_label, requester_type, auth_mode, governance_outcome,
       CASE governance_outcome WHEN 'ALLOWED' THEN 'Allowed' WHEN 'RATE_LIMITED' THEN 'Rate limited' WHEN 'SERVER_ERROR' THEN 'Server error' WHEN 'CLIENT_ERROR' THEN 'Client error' WHEN 'PERMISSION_DENIED' THEN 'Permission denied' WHEN 'POLICY_BLOCKED' THEN 'Policy blocked' WHEN 'POLICY_MASKED' THEN 'Policy masked' ELSE 'Other' END AS outcome_label,
       array_sort(array_distinct(flatten(collect_list(transform(coalesce(service_policy_results, array()), p -> p.name))))) AS policy_names,
       array_sort(array_distinct(flatten(collect_list(transform(coalesce(service_policy_results, array()), p -> p.decision))))) AS policy_decisions,
       count(*) AS requests, count(DISTINCT requester_key) AS distinct_requesters, sum(total_tokens) AS total_tokens
FROM base GROUP BY ALL;
