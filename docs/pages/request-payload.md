# Request payload

Asset code: PAGE-REQUEST-PAYLOAD | Task: X10-DOC-KPI-DEF (2026-12-30)
Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b, D-DOMAIN label-only exception; content says Lakelink Mobile)
Live Page: be309e08-2392-450e-b43d-e5d2b44454b2 (DRAFT). This file is the source draft.
Description: The prompt and response content of one Lakelink Mobile Unity Gateway model request, shown only after redaction.
Synonyms: payload; request and response payload; prompt payload; response payload; payload capture
SOURCE links: https://docs.databricks.com/aws/en/ai-gateway/unified-trace-table/ ; https://docs.databricks.com/aws/en/ai-gateway/inference-tables-serving-endpoints/
RELATED_ASSETS links: Page Unified trace table (6ba9ea87-3f80-451d-9aae-725b56d12ed4); cdm_tmforum.shared_inference.tokenomics_lakelink_frontier_payload

---

## Definition
A request payload at Lakelink Mobile is the content sent to and returned by a Unity Gateway model service for one request: the prompt messages and the response messages.

* Unified trace table (LIVE): attributes `gen_ai.input.messages` and `gen_ai.output.messages` (or `mlflow.spanInputs` and `mlflow.spanOutputs`) on the model service's SERVER span. The response is empty when the request fails.
* Inference payload tables (fallback): columns `request` and `response` in `cdm_tmforum.shared_inference.tokenomics_lakelink_*_payload`, for the five Lakelink Mobile services only, with documented landing lag of up to one hour.
* `system.ai_gateway.usage` holds no payloads.

## Business use
Builders and reviewers see what a coding agent actually sent and got back, next to its tokens, to explain token use and find waste. Before any booth surface, payloads pass privacy rules PR-1 to PR-7 plus PR-9: redact emails, secrets and tokens, user-name paths, IP addresses and non-allowlisted customer or demo names; truncate to 1,000 characters for the request (last user message only) and 600 for the response; never show system prompts of non-project assets. The full redacted payload appears only in the Traces UI for users who already have access.

## How it is measured
* Shown in `cdm_tmforum.tokenomics.tokenomics_coding_agent_live_v` as redacted snippets via `cdm_tmforum.tokenomics.tokenomics_redact_payload(text, max_chars)`.
* Metric view `cdm_tmforum.tokenomics.tokenomics_coding_agent_metrics` (planned): KPI-PAYLOAD-CAPTURE-LAG, which tracks the seconds from request to a visible payload row and the share of requests that have one.
* Status as of 2026-12-30: not yet measurable. The unified trace table does not exist for this project yet (X-HUMAN-TRACE-TABLE, blocked on the CEO), so the live view and the metric view are not built. The X10 spec baseline (2026-12-13) recorded 0 coding-agent requests through the lakelink-* services.
