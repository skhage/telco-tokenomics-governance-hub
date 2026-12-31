# Unified trace table

Asset code: PAGE-UNIFIED-TRACE-TABLE | Task: X10-DOC-KPI-DEF (2026-12-30)
Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b, D-DOMAIN label-only exception; content says Lakelink Mobile)
Live Page: 6ba9ea87-3f80-451d-9aae-725b56d12ed4 (DRAFT). This file is the source draft.
Description: The Unity Catalog table where Unity Gateway writes every Lakelink Mobile model and MCP request and response as OpenTelemetry spans.
Synonyms: trace table; gateway trace table; OTel trace table; Unity Gateway traces; span table
SOURCE links: https://docs.databricks.com/aws/en/ai-gateway/unified-trace-table/ ; https://docs.databricks.com/aws/en/ai-gateway/unified-trace-table-reference/
RELATED_ASSETS links: Page Coding agent session (75c51d6c-1ac2-4957-9fd2-4daa657463d6); Page Request payload (be309e08-2392-450e-b43d-e5d2b44454b2)

---

## Definition
The unified trace table is one Unity Catalog table that captures every request and response across all Unity Gateway services in OpenTelemetry format. Each row is one span; the table is clustered by `time`. Gateway spans use `SPAN_KIND_SERVER` for a request, `SPAN_KIND_CLIENT` for a downstream call and `SPAN_KIND_INTERNAL` for a policy evaluation or approval. A metastore admin creates it once, and logging then applies to all services.

Key columns: `time`, `date`, `service_name`, `trace_id`, `span_id`, `parent_span_id`, `kind`, `start_time_unix_nano`, `end_time_unix_nano`, `attributes` (VARIANT, read with bracket syntax such as `attributes:['enduser.id']`), `events` (policy evaluations) and `status`.

Documented limits:
* Delivery is best-effort. Most traces arrive within seconds; for new tables they can take up to an hour.
* Traces are not guaranteed for 401, 403, 429 or 500 errors.
* Attributes over 3 MiB are truncated and the span is marked `databricks.trace.payload_truncated`.
* By default only the table owner can query it; access needs grants and ABAC row filters.
* It complements, and does not replace, audit logs as the system of record.

## Business use
For Lakelink Mobile it is the only source that holds the request payload and token counts in one row with a chance of near-immediate visibility. That makes it the LIVE source for the coding agent live view. The Gateway Observability > Traces UI reads it and is the zero-build booth surface for payloads (D-BUILTIN-FIRST). The `*_otel_spans` tables in other project schemas are not this table and are never used for Lakelink Mobile figures.

## How it is measured
* LIVE source for `cdm_tmforum.tokenomics.tokenomics_coding_agent_live_v` and metric view `cdm_tmforum.tokenomics.tokenomics_coding_agent_metrics` (both planned, X10).
* Freshness KPI: KPI-PAYLOAD-CAPTURE-LAG (seconds from request to visible row, p50/p95). A "within seconds" claim is allowed only if the measured p95 is 60 s or less; otherwise the measured p95 is stated.
* Status as of 2026-12-30: not yet measurable. The unified trace table does not exist for this project yet (X-HUMAN-TRACE-TABLE, blocked on the CEO), so the live view and the metric view are not built. The X10 spec baseline (2026-12-13) recorded 0 coding-agent requests through the lakelink-* services.
