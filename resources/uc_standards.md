# Lakelink Mobile AI Tokenomics Hub: Unity Catalog Standards

Owner: @data-planner (task S0-DP-STANDARDS, 2026-12-06). Applies to every UC object this project creates. Company name in every object, comment and value is **Lakelink Mobile** (never the plan's "Lakelink Wireless", never a real company name). @qa audits against this file; @data-planner audits in S1-DP-COMMENTS.

## 1. Layout (D-CATALOG)

| Schema | Holds | Write rule |
| --- | --- | --- |
| `cdm_tmforum.tokenomics` | Masked views over built-in telemetry, metric views, privacy UDFs, registered models | Project agents only |
| `cdm_tmforum.shared_inference` | Per-service inference (payload) tables written by Unity Gateway | Written by the platform; no project DML or deletes |
| `cdm_tmforum.common` | Shared reference data | Additive only |

Real usage only (directive #10, D-SCOPE-REAL-USAGE, D-BUILTIN-FIRST): sources are `system.ai_gateway.usage`, inference tables, the trace table, `system.billing.usage` and `system.billing.list_prices`. No synthetic tables, no budget columns, no custom `gateway_logs`. Plan-era tables are retired under S1-LEGACY-SYNTH-TABLES / S1-RETIRE-PLAN-TABLES.

Before creating any object, record the reuse check (directive #9) in the task status_notes.

## 2. Naming

* Prefix every object the project creates with `tokenomics_` (tables, views, metric views, functions, models, volumes).
* snake_case, lowercase, ASCII only. No customer, person or partner names.
* Suffixes by type:

| Type | Pattern | Example |
| --- | --- | --- |
| View | `tokenomics_<subject>_v` | `tokenomics_gateway_usage_v` |
| Governance view | `tokenomics_gov_<subject>_v` | `tokenomics_gov_request_outcomes_v` |
| Metric view (one per KPI family) | `tokenomics_<family>_metrics` | `tokenomics_spend_metrics` |
| SQL UDF / mask function | `tokenomics_<verb>_<noun>` | `tokenomics_mask_requester` (illustrative) |
| Registered model | `tokenomics_<purpose>` | `tokenomics_task_classifier` |
| Inference table | `tokenomics_<service>_payload` (gateway-set prefix) | `tokenomics_lakelink_telco_payload` |

* Columns: snake_case; units in the name where ambiguous (`_usd`, `_tokens`, `_ms`, `_pct`); dates `_date`, timestamps `_time` or `_ts`; booleans `is_` / `has_`; counts `_count`.
* Keep built-in column names unchanged when a view passes them through (e.g. `event_time`, `destination_model`), so lineage to `system.ai_gateway.usage` stays obvious.
* Model services and endpoints: `lakelink-<role>` (kebab-case), per plan and D-FRONTIER-FALLBACK.

## 3. Comments

Every schema, table, view, metric view, function and model has a comment, and **every column** has a comment. Zero blank column comments is the exit check.

Object comment template (one paragraph, <= 1,000 chars):

`Lakelink Mobile AI Tokenomics Hub: <what it is>. Grain: <one row per ...>. Source: <built-in table(s) or upstream view>. <Filters / window, e.g. this workspace only>. <Privacy rules applied (PR-n, resources/privacy_rules.md)>. Owner <@role> (<task code>).`

Column comment rules:

* Say what the value means, its unit and its allowed values or format. Example: `Total tokens (input + output) for the request.`
* Masked or aliased columns name the rule: `Requester, hashed per PR-1; telco-sellers see a group label.`
* Keys: `PK` / `FK -> <table>.<column>`.
* Do not restate the column name, do not use "TBD".
* KPI logic is not written in column comments. Measures in metric views reference the KPI code (e.g. `KPI-COST-PER-1K-TOKENS`) owned by @doc-sme in `knowledge_assets`; @doc-sme owns the definition text, @data-planner owns that the comment exists and is accurate.
* Inference (payload) tables are created by Unity Gateway without comments. @data-planner adds table and column comments after creation; this is allowed metadata DDL, not DML.
* Comments live in the source DDL (`src/views/*.sql`, `src/metric_views/*.yaml`) so a redeploy does not wipe them. Comments applied by `COMMENT ON` / `ALTER ... ALTER COLUMN ... COMMENT` must be mirrored into the DDL file in the same change.

## 4. Tags

* Governed tag `telco_project = tokenomics_governance_hub` on every catalog object the project owns: schemas, tables, views, metric views, volumes, registered models. Apps carry it in their description/budget policy where tags are not supported; model services carry the marker `[telco_project=tokenomics_governance_hub]` in their comment (UC model services do not accept tags).
* Optional free-form tags: `tokenomics_layer` (`telemetry_view`, `metric_view`, `reference`, `inference_table`, `governance`), `tokenomics_owner` (persona, e.g. `data-engineer`).
* Column tag `tokenomics_pii = masked` on any column a mask or hash protects.
* Do not remove platform-set tags (e.g. `product = ai-gateway` on inference tables).
* Status 2026-12-06: the tag value is still rejected (`UC_TAG_POLICY_VALUE_NOT_ALLOWED`, tracked in S0-HUMAN-TAG-VALUE). Until a human adds it to the `telco_project` tag policy, no tag is applied; every object comment ends with `[telco_project=tokenomics_governance_hub]` as an interim marker so the tagging pass can find it.

## 5. Privacy and access

* Demo surfaces read only `tokenomics_*` views, never `system.*` directly.
* Requester identity and non-allowlisted endpoint names follow resources/privacy_rules.md (PR-1..PR-6) and are enforced with UC column masks.
* Grants: `telco-builders` full, `telco-sellers` viewer, scoped to project schemas (directive #8, D-SELLER-EXECUTE).

## 6. Audit checklist (S1-DP-COMMENTS and every later sprint)

1. Object name matches section 2.
2. Object comment present and follows the template.
3. `information_schema.columns` shows 0 blank comments for the object.
4. Tag present (or interim marker while S0-HUMAN-TAG-VALUE is open).
5. Comment text says Lakelink Mobile and names no real company or person.
6. DDL file in `src/` matches the live comment.

## 7. Agentic objects: `tokenomics_agent_*` / `tokenomics_mcp_*` (X1-X3)

Owner: @data-planner (task X3-DP-CATALOG-STANDARDS, 2026-12-11). Applies to the scope-expansion views (directive #11, D-SCOPE-EXPANSION-AGENTIC) on top of sections 1-6. Sources are built-in only: `system.ai_gateway.usage`, the UC REST registries (model, MCP and agent services, apps and their SPs, Genie spaces, supervisor agents, Agent Bricks tiles, UC skills), UC grants, and the OTel trace table once it exists (X-HUMAN-TRACE-TABLE). No new registry product and no synthetic rows (directive #10).

### 7.1 Object names (reserved)

| Object | Type | Task | Grain |
| --- | --- | --- | --- |
| `tokenomics_agent_catalog_v` | View | X3-DE-AGENT-CATALOG-VIEW | One row per agentic asset (asset_type + asset_full_name) |
| `tokenomics_agent_run_v` | View | X1-DE-AGENT-RUN-VIEW | One row per agent run (trace id, or session proxy until traces exist) |
| `tokenomics_mcp_registry_v` | View | X2-DE-MCP-REGISTRY-VIEW | One row per MCP service |
| `tokenomics_mcp_tool_snapshot` | Managed Delta table, append-only | X2-DE-TOOL-SNAPSHOT | One row per snapshot_date x MCP service x tool |
| `tokenomics_mcp_tool_diff_v` | View | X2-DE-TOOL-SNAPSHOT | One row per detected tool change |
| `tokenomics_gov_mcp_least_privilege_v` | Governance view | X2 least-privilege report | One row per grantee x MCP service |
| `tokenomics_agent_run_metrics` | Metric view | X1-DOC-MV-AGENT-RUN (@doc-sme) | KPI family over `tokenomics_agent_run_v` |
| `tokenomics_agent_catalog_metrics` | Metric view | X3-DOC-KPI-CATALOG (@doc-sme) | KPI family over `tokenomics_agent_catalog_v` |
| `tokenomics_alias_asset` | SQL UDF (PR-8) | DP-DE-ALIAS-ASSET-UDF-20261211 | n/a |

Any other agentic object uses `tokenomics_agent_<subject>_v` or `tokenomics_mcp_<subject>_v`. Assistant and agent naming follows directive #8 in every name, value and comment.

### 7.2 Shared column vocabulary

Use these names and allowed values in every agentic object so the views join and the metric views stay consistent.

| Column | Type | Meaning / allowed values |
| --- | --- | --- |
| `asset_type` | STRING | `model_service`, `mcp_service`, `agent_service`, `app`, `genie_space`, `supervisor_agent`, `agent_bricks_tile`, `uc_skill` |
| `asset_full_name` | STRING | UC 3-part name or object id, after PR-8 aliasing. PK with `asset_type` |
| `asset_display_name` | STRING | Name after PR-8 (`Partner <asset_type>` for non-project assets) |
| `is_project_asset` | BOOLEAN | TRUE when the asset is in `cdm_tmforum.tokenomics`, carries the `telco_project` tag/marker, or its name starts `lakelink` |
| `owner_key` | STRING | Owner after PR-1 (`user-xxxxxxxx` / `sp-xxxxxxxx`, or the group label for non-builders); NULL when no owner |
| `has_owner` | BOOLEAN | Owner is set |
| `run_as_key` | STRING | Identity the asset calls the gateway as, after PR-1 |
| `run_as_type` | STRING | `service_principal`, `user`, `unknown` (from `requester_type`) |
| `is_human_identity` | BOOLEAN | TRUE when `run_as_type = 'user'` (identity hygiene KPI) |
| `grantee` | STRING | Group name only if in (`telco-builders`, `telco-sellers`); other groups become `Other Lakelink Mobile group`; users and SPs go through PR-1 |
| `privilege` | STRING | UC privilege as returned by the grants API (e.g. `EXECUTE`, `USE_CONNECTION`) |
| `policy_count` / `has_policy` | INT / BOOLEAN | Service policies or guardrails attached (rate limits counted separately in `rate_limit_count`) |
| `auth_type` | STRING | MCP auth mode as returned by the API (e.g. `OAUTH`, `PAT`, `SERVICE_PRINCIPAL`), passed through |
| `tool_name` | STRING | Tool name; passed through for `system.ai.*` MCPs, PR-8 alias for others |
| `tool_count` | INT | Tools exposed after `include_tool_selectors` |
| `tool_schema_hash` | STRING | `sha2(to_json(tool definition), 256)` of name + description + input schema |
| `change_type` | STRING | `added`, `removed`, `schema_changed` (diff view only) |
| `snapshot_date` | DATE | UTC date the snapshot ran |
| `run_key` | STRING | Salted hash of the trace id or `session_metadata.client_session_id` (PR-5: raw session ids never leave the view) |
| `run_source` | STRING | `otel_trace` or `session_proxy` |
| `step_count`, `tool_call_count`, `model_call_count`, `retry_count` | BIGINT | Per run; retries from `routing_information.attempts` |
| `input_tokens`, `output_tokens`, `total_tokens`, `reasoning_tokens` | BIGINT | Built-in names kept; `reasoning_tokens` NULL when the provider does not report it (never 0 as a stand-in) |
| `run_start_time`, `run_end_time`, `last_activity_time` | TIMESTAMP | UTC |
| `calls_w30`, `tokens_w30` | BIGINT | Inside W30 only (D-BOOTH-WINDOW) |
| `calls_live`, `tokens_live`, `live_as_of_time` | BIGINT / TIMESTAMP | From 2026-12-04 00:00 UTC onward; never summed with `_w30` columns (D-MV-W30-ONLY) |
| `claim_label` | STRING | `MEASURED`, `LIVE`, `PROXY` (D-SCALE-CLAIMS; session-proxy runs are always `PROXY`) |

KPI flags such as `is_runaway`, `is_retry_storm` or `is_orphaned` are NOT view columns. Their thresholds are KPI logic owned by @doc-sme and live as metric view measures/dimensions (section 3).

### 7.3 Privacy (directive #10, resources/privacy_rules.md)

* PR-1 applies to every person or SP identity: owners, creators, run-as identities, requesters and grantees. Reuse `tokenomics_mask_requester`; never select raw emails or application ids.
* PR-8 (new) applies to asset names: non-project apps, Genie spaces, supervisors, tiles, agent services, custom MCP services and their tool names are aliased by `tokenomics_alias_asset`.
* Never select free-text descriptions, instructions, comments or system prompts of non-project assets; they carry other customers' and people's names.
* PR-4/PR-5 still apply: no ip, user agent, url, source ids or raw session ids.
* Column tag `tokenomics_pii = masked` on every PR-1 / PR-8 output column (`owner_key`, `run_as_key`, `grantee`, `asset_full_name`, `asset_display_name`, `tool_name`, `run_key`).

### 7.4 Comments and tags

* Object comment follows the section 3 template and also states the window (`W30` / `LIVE`) and the claim label. Example for the catalog view:
  `Lakelink Mobile AI Tokenomics Hub: catalog of agentic assets (model, MCP and agent services, apps and their service principals, Genie spaces, supervisor agents, Agent Bricks tiles, UC skills). Grain: one row per asset_type and asset_full_name. Source: Unity Catalog and workspace registries, UC grants, system.ai_gateway.usage (this workspace only). Activity columns: W30 = [2026-11-04, 2026-12-04) UTC, plus LIVE columns from 2026-12-04. Privacy: PR-1 identities, PR-8 asset names, no free-text descriptions. Owner @data-engineer (X3-DE-AGENT-CATALOG-VIEW). [telco_project=tokenomics_governance_hub]`
* Every column comment follows section 3 and names its rule (`PR-1`, `PR-8`) or its window (`W30`, `LIVE`).
* Tags: `telco_project = tokenomics_governance_hub` (interim marker while S0-HUMAN-TAG-VALUE is open), `tokenomics_layer = governance` for catalog, registry, least-privilege and diff views, `telemetry_view` for `tokenomics_agent_run_v`, `metric_view` for metric views.
* DDL lives in `src/views/` as `6x_agent_*.sql` / `7x_mcp_*.sql` with comments inline (section 3).

### 7.5 Extra audit checks for agentic objects

7. 0 values containing `@` in any identity or name column.
8. Every non-project asset name and custom MCP tool name is aliased (PR-8).
9. No `_w30` and `_live` column is combined in one expression or measure.
10. `run_source = 'session_proxy'` rows carry `claim_label = 'PROXY'`.
11. No column holds a KPI threshold flag; thresholds live in the metric view.
