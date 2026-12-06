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
