# Lakelink Mobile Tokenomics Hub: Coding Agent Live View Spec (X10)

Owner: @data-planner. Task: X10-DP-SPEC (2026-12-13). Request: D-CODING-AGENT-LIVE. Feeds: X10-DE-LIVE-VIEW (@data-engineer), X10-ML-UG-SETUP (@ml-engineer), X10-DOC-KPI-DEF / X10-DOC-MV (@doc-sme), X10-DA-LIVE-PAGE (@data-analyst), X10-APP-LIVE-TAB (@app-developer), X10-QA-E2E (@qa).

Goal: Lakelink Mobile builders run coding agents (Claude Code, Codex, Genie Code) through the Lakelink Mobile Unity Gateway model services. The workspace shows each request's payload and tokens as soon as the platform makes them visible. Every figure is labelled LIVE (trace table) or PROXY (usage), with an as-of UTC time, and is never added to W30 (D-BOOTH-WINDOW, D-MV-W30-ONLY).

## 1. Built-in-first and reuse check

| Option | Decision | Why |
| --- | --- | --- |
| Gateway Observability > Traces UI | USE (zero-build path, primary booth surface for payloads) | Native. Shows full request/response per span to users with access. Needs X-HUMAN-TRACE-TABLE. |
| Unified trace table (Beta) | USE as the LIVE source for `tokenomics_coding_agent_live_v` | Only source with payload + tokens in one row and a chance of near-immediate visibility. Absent today (X-HUMAN-TRACE-TABLE blocked on CEO). |
| `system.ai_gateway.usage` `session_metadata` | USE as the PROXY source (no payloads) | Has coding_agent, agent_version, surface, session/subagent ids and full token detail. |
| Existing `cdm_tmforum.tokenomics.tokenomics_agent_run_v` | REUSE for run/session grain PROXY | Already groups usage by client_session_id + client_subagent_id with PR-1/PR-5 masks and list cost. No new proxy view is needed. |
| Existing `cdm_tmforum.tokenomics.tokenomics_gateway_usage_v` | REUSE for request grain PROXY tokens | Masked, but it has no session columns. If the live page needs a request-level PROXY feed with coding_agent, add `coding_agent`, `agent_version`, `surface` and a hashed `run_key` to this view; do not build a new one. |
| Inference tables `cdm_tmforum.shared_inference.tokenomics_lakelink_*_payload` (5) | USE as payload fallback only for lakelink-* services | Hold raw request/response JSON, but only for Lakelink Mobile services and with documented landing lag up to 1h. |
| `*_otel_spans` / `*_trace_unified` tables in `cdm_tmforum.ccd_intelligence` and `cdm_tmforum.tmf_enterprise` | REJECT | Other projects' MLflow trace storage, 0 rows of Lakelink Mobile gateway traffic. Never use for booth figures. |

## 2. Field-to-source map

| Field the CEO wants | LIVE: unified trace table (SERVER span of a model service) | PROXY: system.ai_gateway.usage | Fallback: inference payload table | Booth treatment |
| --- | --- | --- | --- | --- |
| Event time | `time` / `start_time_unix_nano` | `event_time` | `event_time` | Show UTC |
| Trace / request join key | `trace_id`, `attributes:['databricks.request_id']` | `request_id`, `invocation_metadata.trace_id` | `request_id` | `request_id` kept (PR-5); `trace_id` kept for drill-through to Traces UI |
| Prompt payload | `attributes:['gen_ai.input.messages']` (or `mlflow.spanInputs`) | none | `request` | PR-9 redact + truncate |
| Response payload | `attributes:['gen_ai.output.messages']` (or `mlflow.spanOutputs`; empty on failure) | none | `response` | PR-9 redact + truncate |
| Input / output tokens | `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens` | `input_tokens`, `output_tokens` | parse from `response.usage` | Show as is |
| Cache read / cache write / reasoning tokens | `mlflow.chat.tokenUsage` (JSON string) | `token_details.cache_read_input_tokens`, `cache_creation_input_tokens`, `output_reasoning_tokens` | parse from `response.usage` | Show as is; NULL reasoning stays NULL |
| Model | `gen_ai.request.model`, `databricks.destination_id` | `destination_model` | `destination_model` | Show as is (system.ai names) |
| Service | `service_name` | `service_name` / `endpoint_name` | table name | PR-2 alias |
| Coding agent + version | client spans only (needs client-side span ingestion, Beta) | `session_metadata.coding_agent`, `agent_version`, `surface` | none | Pass through; client-reported, not verified by the gateway |
| Session / subagent id | client spans or `trace_id` | `session_metadata.client_session_id`, `client_subagent_id` | none | PR-5: salted hash only (`run_key`, same salt as tokenomics_agent_run_v) |
| Latency / TTFB | `databricks.latency_ms`, `databricks.time_to_first_byte_ms` | `latency_ms`, `time_to_first_byte_ms` | `latency_ms`, `time_to_first_byte_ms` | Show as is |
| Status | `status.code`, `http.response.status_code`, `error.type` | `status_code` | `status_code` | Show as is |
| Retry | `databricks.action` (initial_attempt / retry) | `routing_information.attempts` | none | Show as is |
| Requester | `enduser.id`, `databricks.requester_type` | `requester`, `requester_type` | `requester` | PR-1 `tokenomics_mask_requester` |
| Cost | derived | derived | derived | See section 8. Label "SUBSET OF FM TOKEN SPEND, list price". Never summed with total AI spend. |
| Dropped columns | `databricks.url`, `workspace_id`, `resource`, `events` detail beyond policy name/decision | `ip_address`, `url`, `user_agent`, creators, source_details | `url`, `request_tags` other than PR-3 keys | PR-4 |

Filter for the live view: service_name in the Lakelink Mobile allowlist (PR-2: `cdm_tmforum.tokenomics.lakelink-*`) AND (`request_tags['lakelink_app'] = 'coding_agent'` OR coding agent present). Genie Code turns: include only if X10-ML-UG-SETUP confirms they land in the trace table; label them `Genie Code`.

## 3. Freshness and latency targets

| Source | Documented | Measured here | Claim allowed |
| --- | --- | --- | --- |
| Unified trace table | best-effort, no SLA in docs | not measurable yet (table absent). X10-ML-UG-SETUP measures request-to-row seconds for 5 prompts per agent. | LIVE. Say "in seconds" only if p95 <= 60 s; otherwise state the measured p95 |
| Gateway Traces UI | reads the trace table | measure in X10-ML-UG-SETUP | same as above |
| system.ai_gateway.usage | about 1 h | snapshot 2026-12-13 13:22 UTC: newest workspace row 11:40:40 UTC, 101 min behind | PROXY, as-of = max(event_time); never "real time" |
| Inference payload tables | up to 1 h | not measurable at rest: payload `event_time` equals usage `event_time` (152/152 frontier rows matched, median difference 0 s), so it records request time, not landing time | PROXY fallback; measure landing lag live in X10-ML-UG-SETUP |

Targets: live view query <= 3 s warm on the published warehouse for the last 15 minutes; app tab poll every 10 s; dashboard page refresh at the fastest schedule allowed; every surface prints `LIVE as of <max(time) UTC>` (or `PROXY as of`).

## 4. Baseline evidence (system.ai_gateway.usage, this workspace, last 30 days to 2026-12-13)

| coding_agent | Requests | Sessions | Subagent ids | Versions | Rows with trace_id |
| --- | --- | --- | --- | --- | --- |
| claude-code | 47,804 | 136 | 411 | 7 | 505 |
| codex | 468 | 21 | 21 | 0 | 0 |
| Genie | 56,265 | 0 | 0 | 0 | 1,090 |
| Pi | 123 | 0 | 0 | 0 | 0 |
| (none) | 546,161 | 0 | 0 | 0 | 2,407 |

* 0 coding-agent requests have gone through the lakelink-* services so far (lakelink-telco 159, lakelink-open 154, lakelink-frontier 152, lakelink-optimized-route 23, lakelink-default-route 12 requests, all scripted). X10-ML-UG-SETUP creates the first ones.
* All 5 lakelink-* services log to inference tables `cdm_tmforum.shared_inference.tokenomics_lakelink_{frontier,open,telco,optimized_route,default_route}_payload`.
* Genie rows carry no session ids, so Genie Code sessions need the trace table.

## 5. Payload privacy (PR-9, added to privacy_rules.md)

See `privacy_rules.md` PR-9. Summary: redact emails, secrets and tokens, user-name paths, IP addresses and non-allowlisted customer/demo names; truncate to 1,000 chars (request: last user message only) and 600 chars (response); never show system prompts of non-project assets; full redacted payload only in the Traces UI for users who already have access.

## 6. Naming and tagging

* Views: `cdm_tmforum.tokenomics.tokenomics_coding_agent_live_v` (request grain, LIVE). Metric view: `cdm_tmforum.tokenomics.tokenomics_coding_agent_metrics` (@doc-sme). Redaction UDF: `cdm_tmforum.tokenomics.tokenomics_redact_payload(text STRING, max_chars INT)`.
* Trace table (CEO): suggested `cdm_tmforum.tokenomics_traces.<table>`; record the final name in X-HUMAN-TRACE-TABLE.
* Every object: column comments citing source field and privacy rule, `claim_label` column (LIVE or PROXY), `telco_project = tokenomics_governance_hub` tag, company name Lakelink Mobile in all comments.

## 7. Acceptance checks for X10-DE-LIVE-VIEW / X10-QA-E2E

1. Token sums for the same request_ids tie to system.ai_gateway.usage once usage catches up (difference 0).
2. 0 matches of the PR-9 email, secret and user-path patterns in a 100-row sample of the redacted columns.
3. 0 raw session ids, requester emails, IPs or URLs in the view.
4. 0 rows from non-allowlisted services.
5. Measured p50/p95 request-to-visible seconds recorded for Traces UI, view, dashboard page and app tab.
6. Cost: W30 `sum(list_cost_usd)` <= W30 Allocated TOKEN cost in `tokenomics_showback_v`, and no tile, metric view measure or Genie answer adds it to `total_ai_spend_usd` or `all_serving_spend_usd` (section 8).
7. Traffic class: every row has `traffic_class`; W30 builder/test share is shown next to any agent-run cost figure (section 8d).

## 8. Cost method (CFO-Q-20261213-4, added 2026-12-14)

### 8a. Cost scope

* **Measure:** `list_cost_usd` (DECIMAL(38,6)). Foundation Model TOKEN list-price cost only. No COMPUTE_TIME, no GPU_MODEL, no MODEL (custom serving), no FEATURE, no AI_GATEWAY bytes.
* **Method (same as `tokenomics_agent_run_v`, reuse, do not re-derive):** for each request, `total_tokens x usd_per_token`. `usd_per_token` = endpoint-day rate from `tokenomics_showback_v` = sum(cost_usd) / sum(total_tokens) for `usage_type = 'TOKEN'`, per `usage_date` x `billed_endpoint`. `tokenomics_showback_v` is itself `system.billing.usage` x `system.billing.list_prices` (FOUNDATION_MODEL). Requests with no priced endpoint-day add 0 and are counted in `priced_requests`.
* **Rate basis as built today:** the view filters `bucket IN ('Allocated','Unallocated')`, but showback buckets are `Allocated`, `Unattributed`, `Unpriced`. So the rate is the Allocated rate only; Unattributed cost (no tokens) is not spread. This is a conservative list-price proxy, not a reconciliation. Filed DP-DE-AGENT-RUN-RATE-BUCKET-20261214 to make the filter explicit.
* **LIVE source:** when the trace table lands, `tokenomics_coding_agent_live_v` uses the same rate joined on `to_date(time)` and billed endpoint. Requests newer than the latest billed `usage_date` get `list_cost_usd = NULL` and `cost_status = 'pending_billing'` (never 0, never an extrapolated rate).
* **Evidence (2026-12-14, W30 = [2026-11-04, 2026-12-04) UTC):**

| Figure | Value | Source |
| --- | --- | --- |
| Agent-run list cost, W30 | $2,752.81 (493 runs, 39,385 steps, 39,373 priced, 8,224,756,675 tokens) | `tokenomics_agent_run_v` run_window = 'W30' |
| Agent-run list cost, LIVE / PRE_W30 | $622.66 (95 runs) / $189.02 (186 runs) | same |
| FM TOKEN spend, W30, showback | $3,174.39 = Allocated $2,907.43 (8,667,550,610 tokens) + Unattributed $266.96 + Unpriced $0.00 (103,398,995 tokens) | `tokenomics_showback_v` usage_type = 'TOKEN' |
| Foundation Model spend (pay-per-token), W30 | $5,115.42 | MEASURE(total_ai_spend_usd), as stated in the D-SCALE-CLAIMS amendment 2026-12-14 (not re-queried in this run) |
| Total AI serving spend, W30 | $8,734.12 | MEASURE(all_serving_spend_usd), as stated in the D-SCALE-CLAIMS amendment 2026-12-14 (not re-queried in this run) |
| Agent-run share | 86.7% of FM TOKEN showback, 53.8% of FM spend, 31.5% of Total AI serving spend | derived |

### 8b. LIVE vs W30 labelling

* `claim_label`: `LIVE` (trace table) or `PROXY` (usage session metadata). `run_window` / `cost_window`: `W30`, `LIVE` (from 2026-12-04 00:00 UTC), `PRE_W30`.
* Booth W30 figures (D-BOOTH-WINDOW) come from `run_window = 'W30'` only. LIVE figures print `LIVE as of <max(time) UTC>` and are never added to, averaged with, or shown as a share of W30 totals (D-MV-W30-ONLY). A share like 8a's "86.7% of TOKEN spend" is allowed only when numerator and denominator are both W30.
* `tokenomics_coding_agent_metrics` (@doc-sme) exposes LIVE measures only; W30 agent-run cost stays in `tokenomics_agent_run_metrics`.

### 8c. Column comment and claim label

* Column comment for `list_cost_usd` in both views and the metric view measure: "SUBSET OF FM TOKEN SPEND, PROXY. List-price USD = total_tokens x endpoint-day Allocated TOKEN rate from tokenomics_showback_v. Already included in Foundation Model spend (total_ai_spend_usd) and Total AI serving spend (all_serving_spend_usd); never add it to either. No COMPUTE_TIME."
* Booth label on every tile: `SUBSET OF FM TOKEN SPEND` plus `LIVE` or `PROXY`. Tiles may show it beside the total or as a share of the same-window total, never stacked on it or summed with it.
* The metric view puts this measure in its own view (no join to the spend metric view), so a Genie or dashboard query cannot sum it with spend measures.

### 8d. Builder / test traffic flag

* Evidence: in W30 one masked owner, `user-556891c5` (user, claude-code), holds $2,685.14 of $2,752.81 agent-run cost (97.5%, 435 of 493 runs). It is the same owner that holds 94% of Allocated showback (CFO-Q-20261211-2).
* Add `traffic_class` STRING (`builder_test`, `business`, `unknown`) to `tokenomics_agent_run_v` and `tokenomics_coding_agent_live_v`. Rules, in order, all on masked keys (never unmask):
  1. `request_tags['lakelink_app']` in (`coding_agent_demo`, `qa`, `smoke_test`) or service = `lakelink-default-route`/`lakelink-optimized-route` scripted tests -> `builder_test`.
  2. `run_as_key` in a builder registry `cdm_tmforum.tokenomics.tokenomics_builder_keys` (masked keys of `telco-builders` members and the agent-swarm service principals, computed with `tokenomics_mask_requester`; no raw ids stored) -> `builder_test`.
  3. `request_tags['lakelink_app']` set to a business app -> `business`.
  4. Otherwise `unknown`.
* Every agent-run cost figure shows the total and the total excluding `builder_test`, with the concentration line "one owner = X%" when any single `run_as_key` holds more than 50%.
* Owner: @data-engineer builds `traffic_class` and the registry inside X10-DE-LIVE-VIEW; the registry is the only new object and is justified because no built-in field marks builder traffic (reuse check: CFO-Q-20261211-2 reports all 32 W30 Allocated owners come from masked_requester, with 0 request_tag and 0 service_tag).
