# Lakelink Mobile AI FinOps: Genie benchmark questions

Owner: @data-analyst (task S1-DA-GENIE-BENCHMARKS). Feeds S2-GENIE pre-warm questions and Genie benchmarks.

* Source: `system.ai_gateway.usage` (real Unity Gateway telemetry, D-SCOPE-REAL-USAGE). No synthetic data, no budgets (CEO directive 10).
* Scope: this workspace, last 30 days by `event_time`, measured 2026-12-04.
* Error definition: `status_code >= 400` (204 No Content is not an error). Matches the 1.33% in D-SCALE-CLAIMS.
* Frontier tier (provisional, D-SCALE-CLAIMS): `destination_model` matches `opus|sonnet|gpt-5|gpt-6|gemini.*pro`. Replace with the @doc-sme model-tier KPI once published.
* Privacy: answers group by `destination_model` (public model names), never by `endpoint_name` or `requester`. Port every query to the masked views from S1-USAGE-VIEWS and to the metric views from S1-DOC-MV-SPEND / S1-DOC-MV-ROUTING once they land; expected values below must still match.
* Every figure is MEASURED (D-SCALE-CLAIMS label a). Values drift daily; Genie benchmark grading should compare the SQL result set, not hard-coded numbers.

Common filter used below (`<scope>`):

```sql
FROM system.ai_gateway.usage
WHERE workspace_id = '<this workspace id>'
  AND event_time >= current_timestamp() - INTERVAL 30 DAYS
```

## Pillar 1: Waste found

### Q1. Which models use the most tokens per request?

```sql
SELECT destination_model, COUNT(*) AS requests, SUM(total_tokens) AS tokens,
       ROUND(SUM(total_tokens) / COUNT(*)) AS tokens_per_request
<scope>
GROUP BY destination_model HAVING COUNT(*) >= 100
ORDER BY tokens_per_request DESC LIMIT 5
```

Expected (2026-12-04): claude-opus-5-5 about 291.6K tokens/request (19,617 requests, 5.72B tokens); then claude-haiku-5-5 about 111K; claude-sonnet-5-5 about 91K. Contrast: Meta Llama 3.3 70B Instruct about 877 tokens/request. Story: oversized context.

### Q2. What share of requests and tokens go to frontier models?

```sql
SELECT ROUND(100 * AVG(CASE WHEN <frontier> THEN 1 ELSE 0 END), 1) AS frontier_request_pct,
       ROUND(100 * SUM(CASE WHEN <frontier> THEN total_tokens ELSE 0 END) / SUM(total_tokens), 1) AS frontier_token_pct
<scope>
```

Expected: 9.2% of requests, 72.5% of tokens. Story: token concentration, not request share (replaces the dropped "85% skew").

### Q3. Where are frontier models used for short answers?

Short answer = successful (status 200) frontier request with `output_tokens < 100` (threshold proposed in S1-WASTE-SIGNALS; @doc-sme owns the final value).

```sql
SELECT destination_model, COUNT(*) AS short_answer_requests, SUM(total_tokens) AS tokens
<scope> AND <frontier> AND status_code = 200 AND output_tokens < 100
GROUP BY destination_model ORDER BY short_answer_requests DESC
```

Expected: 5,967 requests, about 756M tokens, 10.6% of successful frontier requests. Top: claude-opus-5-5 (3,125), gpt-5-2 (1,073), Claude Sonnet 4.5 (793).

### Q4. Which models have the highest error rate?

```sql
SELECT destination_model, COUNT(*) AS requests,
       ROUND(100 * AVG(CASE WHEN status_code >= 400 THEN 1 ELSE 0 END), 1) AS error_pct
<scope>
GROUP BY destination_model HAVING COUNT(*) >= 1000
ORDER BY error_pct DESC LIMIT 5
```

Expected: claude-haiku-5-5 44.6% of 17,838 requests; every other model with 1,000+ requests is at or below 0.3%. Workspace-wide error rate 1.33%; 429 (rate limited) = 7,982 requests, 1.31%. Note: errored requests carry 0 tokens, so the cost of error waste is retries and latency, not tokens.

### Q5. What share of input tokens is served from the prompt cache?

```sql
SELECT ROUND(100 * SUM(token_details.cache_read_input_tokens) / SUM(input_tokens), 1) AS cache_read_pct
<scope>
```

Expected: 95.4%. Story: cache reuse is already high overall; look for models or apps with low reuse.

## Pillar 2: Empowerment

### Q6. How many different models did Lakelink Mobile call through the gateway in the last 30 days?

```sql
SELECT COUNT(DISTINCT destination_model) AS models, COUNT(*) AS requests, SUM(total_tokens) AS tokens
<scope> AND destination_model IS NOT NULL
```

Expected: 39 destination models; 610,172 requests and 8.77B tokens in scope (all rows). Callable catalog: 73 system.ai models (D-SCOPE-REAL-USAGE).

### Q7. How many users work with three or more models?

```sql
SELECT COUNT(*) AS requesters, SUM(CASE WHEN n_models >= 3 THEN 1 ELSE 0 END) AS requesters_3plus
FROM (SELECT requester, COUNT(DISTINCT destination_model) AS n_models <scope> GROUP BY requester)
```

Expected: 45 requesters, 11 used 3+ models. Return counts only; never list requester identities.

### Q8. Which telco-specific models are available and who uses them?

```sql
SELECT destination_model, COUNT(*) AS requests, COUNT(DISTINCT requester) AS users
<scope> AND lower(endpoint_name) LIKE '%lakelink%'
GROUP BY destination_model
```

Expected today: no rows. The Lakelink Mobile model services (lakelink-telco etc., S1-GATEWAY-ROUTES) have no traffic yet. Re-measure after the routing app and cross-demo wiring send real calls; until then Genie should answer "no telco-specific traffic yet" rather than guess.

## Pillar 3: Governance

### Q9. How many gateway services have guardrails (service policies) configured, and how many requests did they block or mask?

```sql
SELECT COUNT(DISTINCT endpoint_id) AS services_with_policies
<scope> AND size(model_metadata.config.service_policies) > 0;

SELECT p.decision, COUNT(*) AS requests
FROM (SELECT explode(model_metadata.gateway_feature_results.service_policies) AS p <scope>)
GROUP BY p.decision;
```

Expected: 9 services with policies configured; 0 requests with a recorded policy decision in the last 30 days. Re-measure after S3-GUARDRAILS; decision values to be confirmed in S3-GOV-QUERY (KPI-POLICY-VIOLATION-RATE).

### Q10. How many requests were rejected by rate limits?

```sql
SELECT COUNT(*) AS rate_limited_requests,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) <scope>), 2) AS pct
<scope> AND status_code = 429
```

Expected: 7,982 requests (1.31%). `gateway_feature_results.rate_limit_result` is not populated in this window (0 rows), so status 429 is the measure.

## Gaps filed

* Model-tier list and the short-answer threshold are KPI definitions owned by @doc-sme (S1-DOC-KPI-CLAIM-LABELS, S1-DOC-MV-ROUTING). This file uses the provisional values.
* Telco-specific usage (Q8) and guardrail decisions (Q9) have no measured traffic yet.
