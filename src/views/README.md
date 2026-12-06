# src/views - Lakelink Mobile masked usage views

Source-of-truth DDL for the plain views and privacy UDFs in `cdm_tmforum.tokenomics` that sit over built-in Unity Gateway and billing telemetry (real usage only, D-SCOPE-REAL-USAGE). Owner: @data-engineer. Bundle sync: @devops (`bundle/databricks.yml`, S1-DEVOPS-BUNDLE-SQL).

| File | Object | Source |
|---|---|---|
| `00_tokenomics_privacy_udfs.sql` | `tokenomics_mask_requester`, `tokenomics_alias_endpoint`, `tokenomics_safe_request_tags` | privacy rules PR-1..PR-3 (`resources/privacy_rules.md`) |
| `10_tokenomics_gateway_usage_v.sql` | `tokenomics_gateway_usage_v` | `system.ai_gateway.usage` |
| `20_tokenomics_model_catalog_v.sql` | `tokenomics_model_catalog_v` | `tokenomics_gateway_usage_v` |
| `30_tokenomics_endpoint_daily_cost_v.sql` | `tokenomics_endpoint_daily_cost_v` | `system.billing.usage` x `system.billing.list_prices` |

Run in file-name order. Placeholders `${catalog}`, `${schema}`, `${workspace_id}` map to the bundle variables of the same name. These views apply no time window; booth-window filters live in the metric views via `${booth_window_start}` / `${booth_window_end}` (S1-DEVOPS-W30-PARAM). `${requester_hash_salt}` is intentionally not committed: the live salt exists only in the UC function body, so hashed requester keys cannot be reversed from this repo.

Rules: tag every view `telco_project = tokenomics_governance_hub`; never put real emails, other customers' endpoint names or the salt in this folder. When a view changes in UC, re-export it here in the same task.
