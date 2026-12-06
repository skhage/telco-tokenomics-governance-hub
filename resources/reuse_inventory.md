# Lakelink Mobile AI Tokenomics and Model Governance Hub: Reuse Inventory

Owner: @data-planner (task S0-REUSE-INVENTORY). Written 2026-12-05.
Governing rules: CEO directive #9 (BUILT-IN FIRST), directive #10 (real usage only, no synthetic data, no budgets), decisions D-BUILTIN-FIRST, D-SCOPE-REAL-USAGE, D-SCALE-CLAIMS, D-BOOTH-WINDOW, D-APP-SINGLE.
Tagging: every UC object and app gets `telco_project = tokenomics_governance_hub` (blocked on S0-HUMAN-TAG-VALUE until the tag value is allowed).

Every builder must cite the row for its deliverable in its reuse check (task status_notes). Recommendation values: **reuse** (use as is), **extend** (adapt an existing asset or built-in feature), **build** (nothing built-in covers it), **retire** (drop the plan item).

## 1. Evidence gathered this run

* UC objects in `cdm_tmforum.tokenomics`, `shared_inference`, `common` (information_schema): 3 masked views (`tokenomics_gateway_usage_v`, `tokenomics_endpoint_daily_cost_v`, `tokenomics_model_catalog_v`); 4 inference (payload) tables `shared_inference.tokenomics_lakelink_{frontier,open,telco,classifier}_payload`; 8 plan-era managed tables (`tokenomics.models`, `inference_requests`, `cost_allocations`, `model_evaluations`, `teams`, `governance_policies`, `common.org_hierarchy`, `shared_inference.gateway_logs`). Retirement of those 8 is pending S1-LEGACY-SYNTH-TABLES (@pm) and S1-RETIRE-PLAN-TABLES (@data-engineer).
* Model services (S1-ENDPOINTS): `cdm_tmforum.tokenomics.lakelink-frontier` (system.ai databricks-gpt-5), `lakelink-open` (llama_v3_3_70b_instruct), `lakelink-telco` / WirelessGPT (meta_llama_v3_1_8b_instruct + system prompt); custom serving endpoint `lakelink-classifier` (READY, tagged).
* Existing AI-related metric views found by a name-pattern scan of system.information_schema (not exhaustive): `uaigw_fe.tq_ai_ops.tq_mv_ai_usage`, `uaigw_fe.tq_ai_ops.tq_mv_ai_spend`, `uaigw_fe.cfo_webinar.ai_spend_metrics`, `cdm_tmforum._metrics.resource_ai_model`.
* Existing dashboards (workspace search): 'Unity AI Gateway - Token Chargeback & Governance', 'AI Gateway Usage Analytics' (plus a clone), 'UAIG Coding-Agent Governance & Observability', and several other-customer AI usage dashboards.
* Existing Genie spaces with FinOps/AI titles: 'Telco Bricks AI FinOps', 'Telco Bricks AI Ops', 'FinOps Autopilot', 'AI Ops Prospecting - Genie', plus the Lakelink Mobile S0 probe space (pending deletion).

## 2. Inventory by plan deliverable

| # | Plan deliverable (sprint) | Built-in option / existing asset | Fit | Gaps | Recommendation | Owner |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Schemas tokenomics / shared_inference / common (S1A) | Existing schemas from S1-SCHEMAS (D-CATALOG) | Full | Tags pending S0-HUMAN-TAG-VALUE | reuse | @data-engineer |
| 2 | 7 synthetic plan tables (S1B) | None needed: system.ai_gateway.usage, system.billing.usage + list_prices, inference tables | Built-in covers it | Plan tables conflict with directive #10 | retire (keep at most a small `models` tier reference if @pm decides) | @pm / @data-engineer |
| 3 | shared_inference.gateway_logs (S1C) | Built-in usage tracking `system.ai_gateway.usage` via masked `tokenomics_gateway_usage_v`; per-service inference tables; unified trace table | Full | Inference rows for Lakelink Mobile services arrive only with real traffic | retire custom table; reuse built-ins | @data-engineer |
| 4 | Frontier / open / telco endpoints (S1C) | Unity Gateway model services over system.ai pay-per-token models | Full (done in S1-ENDPOINTS) | GPT-4o external only if a key is supplied (D-FRONTIER-FALLBACK); model services cannot carry UC tags, so the comment carries the project tag | reuse | @ml-engineer |
| 5 | lakelink-classifier (S1C) | No built-in for a custom sklearn router; custom serving endpoint with AI Gateway usage tracking | Partial | Only custom build in serving | build (done) | @ml-engineer |
| 6 | default-route / optimized-route (S1C) | Model service `config.routing` traffic split + fallbacks; Smart Routing (Beta, coding agents only) to be evaluated and documented; Python function only as plan fallback | Full for split/fallback | Task-type routing needs the classifier call before the service call | extend | @ml-engineer (S1-GATEWAY-ROUTES) |
| 7 | Rate limits / showback attribution | `config.rate_limits`; request_tags / usage_context in system.ai_gateway.usage | Full | Coverage and Unallocated bucket open (CFO-Q-20261203-5, CFO-Q-20261204-3) | reuse | @ml-engineer / @data-engineer |
| 8 | Cost and spend (S2A tiles 1-3) | system.billing.usage x system.billing.list_prices via `tokenomics_endpoint_daily_cost_v` | Full | No per-request cost column; unmatched billed_endpoint bucket; COMPUTE_TIME has no gateway rows (CFO-Q-20261204-5) | reuse | @data-engineer |
| 9 | KPI metric views (spend, routing/waste, quality, empowerment, governance) | Pattern: `uaigw_fe.tq_ai_ops.tq_mv_ai_usage` / `tq_mv_ai_spend` (masked user_alias/team, 90-day, requests, tokens, errors, latency, tokens per request) and `uaigw_fe.cfo_webinar.ai_spend_metrics` (wasted cost, cost per request) | Patterns only | Other projects' sources, rolling windows, not Lakelink Mobile scoped, not W30, cfo_webinar costs labelled illustrative | extend (copy YAML structure and synonyms into new Lakelink Mobile views on our masked views; never reference uaigw_fe sources) | @doc-sme (S1-DOC-MV-*) |
| 10 | Model catalog / empowerment view | `tokenomics_model_catalog_v` (from real traffic) + system.ai model list (/ai-gateway/v1/models); `cdm_tmforum._metrics.resource_ai_model` reads TMF `tmf_resource.ai_model`, not gateway data | Partial | Callable-but-unused models need the system.ai listing | extend existing view | @ml-engineer (S1-MODEL-CATALOG) |
| 11 | Model evaluations (S2C MLflow) | `mlflow.genai.evaluate` with built-in scorers; existing experiment lakelink_task_classifier | Full | Benchmarks are new prompts, not history | extend | @ml-engineer (S2-MLFLOW-EXP) |
| 12 | 'Lakelink AI FinOps Command Center' dashboard (S2A) | 'Unity AI Gateway - Token Chargeback & Governance' and 'AI Gateway Usage Analytics' (other owners) | Layout and query patterns | Other owners' datasets, unmasked or other-customer names, no W30 labels, no embedded Genie | extend as pattern only: build a new Lakelink Mobile dashboard on @doc-sme metric views; do not clone datasets or copy names | @data-analyst (S2-DASHBOARD) |
| 13 | 'Lakelink AI FinOps' Genie space (S2B) | 'Telco Bricks AI FinOps' (contract/vendor spend tables in cmegdemos_catalog.ai_governance), 'Telco Bricks AI Ops' (gateway/serving daily marts), 'FinOps Autopilot' (resource cost optimization) | Low: none reads Lakelink Mobile gateway data | Different catalogs and branding | build new space on Lakelink Mobile metric views; reuse benchmark questions from S1-DA-GENIE-BENCHMARKS; embed it in the dashboard | @data-analyst (S2-GENIE) |
| 14 | Governance policies table / guardrails (S3) | Built-in service policies (PII masking, content) on model services; EXECUTE grants; UC column masks for telco-sellers | Full | Evidence query needs real blocked/masked traffic | retire `governance_policies` table; reuse built-ins | @app-developer (S3-GUARDRAILS), @data-engineer (S3-GOV-QUERY) |
| 15 | Permissions story | UC grants to existing groups telco-builders / telco-sellers; tokenomics privacy functions (S1-PRIVACY-RULES) | Full | GRANT EXECUTE awaits CEO (S1-PRIVACY-GRANTS) | reuse | @ml-engineer / @pm |
| 16 | Routing demo app + guardrails cell (S3) | One app `lakelink-mobile-ai-hub` (D-APP-SINGLE); AI Playground considered in S3-APP-REUSE-CHECK | Partial | Booth UI needs routing metadata panel | build one app; 2-for-1 offsets per D-APP-RETIRE | @app-developer |
| 17 | Team / org hierarchy (common.org_hierarchy, teams) | request_tags on calls; masked requester labels | Partial | No budgets (directive #10); team only from tags | retire synthetic tables unless @pm keeps a small team reference | @pm |
| 18 | Cross-demo wiring (S4) | request_tags / usage_context instead of an x-demo-team header | Full | Other demos must send tags | extend | @devops (S4-WIRE-DEMOS) |
| 19 | Booth landing page (S4) | Second page of the Command Center dashboard | Full | Live tile latency (ingestion lag up to about 1h) | extend existing dashboard, no new asset | @data-analyst (S4-LANDING) |
| 20 | Reset routine (S5) | Bundle redeploy (bundle/databricks.yml) for service routing, policies and grants | Partial | Notebook would need a 2-for-1 offset | prefer bundle/script over a new notebook | @data-engineer / @devops |

## 3. Rules for builders

* Never read `uaigw_fe.*`, `cmegdemos_catalog.*` or other-customer assets from Lakelink Mobile objects; copy patterns only.
* Never copy other customers' names, real emails, or account-wide usage figures (17.07M requests) into Lakelink Mobile surfaces (D-BOOTH-WINDOW).
* Booth figures use W30 = [2026-11-04, 2026-12-04) UTC and the MEASURED / ILLUSTRATIVE labels (D-SCALE-CLAIMS).
* Count requests with count(*), not count(DISTINCT request_id) (S1-USAGE-VIEWS finding).
* Any new notebook or app is logged in `asset_ledger` with two offsets.
