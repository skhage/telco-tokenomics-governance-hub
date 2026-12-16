# Lakelink Mobile Tokenomics Hub: Privacy Rules for Gateway Usage Views

Owner: @data-planner. Task: S1-PRIVACY-RULES (2026-12-04). Feeds: S1-USAGE-VIEWS (@data-engineer), @doc-sme metric views, S1-WASTE-SIGNALS, S3-GOV-QUERY, S1-QA-EXIT.

Source: `system.ai_gateway.usage`, filtered to this workspace (workspace_id 7474656585748611). Per D-SCOPE-REAL-USAGE and directive #10, no real person's email and no other customer's or demo's name may appear on any Lakelink Mobile surface.

## Profiling evidence (last 30 days, 2026-12-04)

* 611,483 requests from 45 distinct requesters. 606,618 rows (USER) carry an email in `requester`; 4,865 rows are SERVICE_PRINCIPAL.
* `ip_address` populated on 123,565 rows; `user_agent` and `url` on 125,880 rows.
* `endpoint_metadata.creator` and `model_metadata.config.created_by` carry an email on 579 rows each.
* 47 endpoints: 12 `databricks-*` FMAPI endpoints (485,365 rows), 23 `system.ai.*` model services (47,927 rows), 12 other custom UC services (78,191 rows) whose names carry other demos' and customers' names.
* `request_tags` set on 37,868 rows; keys seen are org, source, team, app, use_case, project, user_id and benchmark ids. Their values hold internal team, tool and person names.

## Rules

| Rule | Column(s) | Treatment | Implementation |
| --- | --- | --- | --- |
| PR-1 | `requester`, `requester_type` | Never expose raw. telco-builders see a stable salted hash key (`user-xxxxxxxx` / `sp-xxxxxxxx`); everyone else, including telco-sellers, sees `Lakelink Mobile user` or `Lakelink Mobile service`. | `cdm_tmforum.tokenomics.tokenomics_mask_requester(requester, requester_type)` |
| PR-2 | `endpoint_name`, `service_name` | Allowlist. Pass through `system.ai.*`, `databricks-*`, `cdm_tmforum.tokenomics.*` and names starting `lakelink`. Everything else becomes `Partner workload - <model>`. | `cdm_tmforum.tokenomics.tokenomics_alias_endpoint(endpoint_name, destination_model)` |
| PR-3 | `request_tags` | Keep only keys `lakelink_team`, `lakelink_app`, `lakelink_use_case`, `demo` (set by Lakelink Mobile callers). Drop all other keys. | `cdm_tmforum.tokenomics.tokenomics_safe_request_tags(request_tags)` |
| PR-4 | `ip_address`, `user_agent`, `url`, `endpoint_metadata.creator`, `model_metadata.config.created_by`, `model_metadata.config.rate_limits[*].principal*`, `gateway_feature_results.rate_limit_result.principal*`, `invocation_metadata.source_details` (job, notebook, cluster, warehouse ids) | Drop. Not selected into any demo view. | View column list |
| PR-5 | `account_id`, `workspace_id`, `request_id`, `endpoint_id`, `destination_id`, `invocation_id`, session ids | Keep only `request_id` (needed for counts and trace joins); drop the rest from demo views. | View column list |
| PR-6 | `endpoint_tags`, `service_tags` | Keep only the `telco_project` key. | `map_filter` in the view |
| PR-8 | Agentic asset names (X1-X3, added 2026-12-11 by @data-planner, X3-DP-CATALOG-STANDARDS): app, Genie space, supervisor agent, Agent Bricks tile, agent service, custom MCP service and custom MCP tool names; asset descriptions, instructions and system prompts | Pass through `system.ai.*`, `cdm_tmforum.tokenomics.*`, names starting `lakelink` and assets marked `telco_project=tokenomics_governance_hub`. Everything else becomes `Partner <asset_type>` plus a stable salted hash suffix (e.g. `Partner app 3f9a1c2e`). Free text of non-project assets is never selected. Owners, creators, run-as identities and grantees go through PR-1. | `cdm_tmforum.tokenomics.tokenomics_alias_asset(asset_name, asset_type)` (to build, DP-DE-ALIAS-ASSET-UDF-20261211) |
| PR-9 | Request/response payloads (X10, added 2026-12-13 by @data-planner, X10-DP-SPEC): trace table `gen_ai.input.messages`, `gen_ai.output.messages`, `mlflow.spanInputs`, `mlflow.spanOutputs`, `gen_ai.tool.call.arguments`, `gen_ai.tool.call.result`; inference table `request`, `response` | Redact before any booth surface, in this order: (a) emails -> `[email]`; (b) secrets and tokens (`dapi...`, `sk-...`, `ghp_`/`github_pat_`, `xox[abp]-`, `AKIA...`, JWT `eyJ...`, `Bearer <token>`, `password=`/`token=`/`secret=` values) -> `[secret]`; (c) user-name paths (`/Users/<name>`, `/Workspace/Users/<name>`, `/home/<name>`, `C:\Users\<name>`) -> `/Users/[user]`; (d) IPv4/IPv6 -> `[ip]`; (e) customer and demo names outside the PR-2/PR-8 allowlist (deny list = the partner/demo name fragments from PR-2 profiling) -> `[partner]`. Then truncate: request = last user message only, max 1,000 chars; response max 600 chars; append `...[truncated]`. Never show system prompts of non-project assets (PR-8). Full redacted payload is shown only in the Gateway Traces UI to users who already hold access; views carry only the redacted, truncated snippets. | `cdm_tmforum.tokenomics.tokenomics_redact_payload(text, max_chars)` (to build in X10-DE-LIVE-VIEW); applied inside `tokenomics_coding_agent_live_v` |
| PR-7 | Free text in any dashboard, Genie answer or app | Genie instructions and app copy must say requesters are pseudonymous and partner workloads are aliased; never join usage to identity tables (`system.access.*`, users API). | Genie instructions, @designer review |

Safe-to-show columns as is: `event_time`, `latency_ms`, `time_to_first_byte_ms`, `destination_type`, `destination_model`, `api_type`, `input_tokens`, `output_tokens`, `total_tokens`, `token_details.*`, `status_code`, `routing_information.attempts[*].{priority,action,status_code,error_code,latency_ms}` (destination names inside attempts go through PR-2), service policy decisions (`gateway_feature_results.service_policies[*].{name,phase,decision}`).

## PR-9 baseline (2026-12-13, 5 lakelink-* inference payload tables, 492 rows)

* Rows with an email pattern in request or response: frontier 1, open 1, telco 1, optimized_route 0, default_route 0.
* Rows with a secret pattern (dapi, sk-, eyJ, ghp_): 0. Rows with a user-name path: 0.
* Request length: max 6,441 chars, median 324 to 756 chars per table. Response max 1,480 chars.
* Coding-agent payloads will be far longer (claude-code averages about 208K input tokens per request in usage), so truncation is required, not optional.

## Where the mask is enforced

* UC column masks attach to tables, not views. Two supported patterns:
  * View pattern (default for S1-USAGE-VIEWS): call PR-1, PR-2, PR-3 inside the view SELECT. The raw column never leaves the view. The `is_account_group_member` check inside PR-1 gives builders and sellers different outputs, which is the permissions story.
  * Table pattern (if @data-engineer materializes a daily table or MV): store the PR-2/PR-3 output plus the PR-1 builder key, then `ALTER TABLE ... ALTER COLUMN requester_key SET MASK` with a mask that returns the group label to non-builders.
* Viewers need SELECT on the views only. EXECUTE on the three functions for `telco-builders` and `telco-sellers` is pending human approval (S1-PRIVACY-GRANTS).

## Verification (2026-12-04, 611,483 rows, run as a telco-builders member)

* PR-1: 0 output values contain `@`; 45 distinct keys for 45 requesters (no collisions).
* PR-2: 0 non-allowlisted endpoints leak their name; 0 outputs contain the other-demo name fragments seen in profiling; outputs map to 12 `Partner workload - <model>` labels.
* PR-3: 0 rows keep any tag today (no caller sets `lakelink_*` keys yet).
* The telco-sellers branch of PR-1 was not executed as a seller; @qa must check it with a telco-sellers member in S1-QA-EXIT.

## Naming and tags

* Functions use the `tokenomics_` prefix and carry a rule comment.
* Tagging `telco_project = tokenomics_governance_hub` fails with UC_TAG_POLICY_VALUE_NOT_ALLOWED until S0-HUMAN-TAG-VALUE is resolved; tag the three functions then.
