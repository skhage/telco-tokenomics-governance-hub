# Coding agent session

Asset code: PAGE-CODING-AGENT-SESSION | Task: X10-DOC-KPI-DEF (2026-12-30)
Domain: Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b, D-DOMAIN label-only exception; content says Lakelink Mobile)
Live Page: 75c51d6c-1ac2-4957-9fd2-4daa657463d6 (DRAFT). This file is the source draft.
Description: A Lakelink Mobile coding agent session groups the gateway requests one coding agent (Claude Code, Codex, Genie Code) sends in one conversation.
Synonyms: coding session; Claude Code session; Codex session; Genie Code session; client session
SOURCE links: https://docs.databricks.com/aws/en/ai-gateway/coding-agent-observability/ ; https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/
RELATED_ASSETS links: Page Agent run (8088e308-23c3-4d8e-974d-1236db1c1a20); Page Live window (6a586eb0-9377-4f06-9a9e-2051746b7f50); cdm_tmforum.tokenomics.tokenomics_agent_run_metrics

---

## Definition
At Lakelink Mobile, a coding agent session is the set of Unity Gateway model requests that one coding agent (Claude Code, Codex or Genie Code) sends during one conversation, including its subagents, through the Lakelink Mobile model services (`cdm_tmforum.tokenomics.lakelink-*`).

* In `system.ai_gateway.usage`, the session is `session_metadata.client_session_id`; `client_subagent_id` separates subagents inside the parent session.
* `coding_agent`, `agent_version` and `surface` are reported by the client in request headers. Unity Gateway does not verify them.
* In the unified trace table, the session is rebuilt from client spans or `trace_id`. Genie rows in usage carry no session ids, so Genie Code sessions need the trace table.

This is the coding-agent, LIVE form of the broader **Agent run** concept (Page "Agent run"). It does not replace it: the W30 PROXY session figures stay on Agent run.

## Business use
Lakelink Mobile builders see the payload and tokens of each coding session soon after each request, and finance sees cost per session as a SUBSET OF FM TOKEN SPEND, never added to total AI spend. Session ids appear only as a salted hash `run_key` (PR-5), and requesters are masked (PR-1).

## How it is measured
* Metric view: `cdm_tmforum.tokenomics.tokenomics_coding_agent_metrics` (planned in X10-DOC-MV) over `cdm_tmforum.tokenomics.tokenomics_coding_agent_live_v` (X10-DE-LIVE-VIEW).
* KPIs: KPI-CODING-AGENT-SESSIONS (session count, requests per session), KPI-CODING-AGENT-TOKENS (tokens per session), KPI-CODING-AGENT-COST-PER-SESSION.
* Claim label: every figure prints `LIVE as of <max(time) UTC>` and is never added to, averaged with, or shown as a share of W30 totals (D-BOOTH-WINDOW, D-MV-W30-ONLY). W30 PROXY sessions: `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics` (KPI-AGENT-SESSIONS).
* Status as of 2026-12-30: not yet measurable. The unified trace table does not exist for this project yet (X-HUMAN-TRACE-TABLE, blocked on the CEO), so the live view and the metric view are not built. The X10 spec baseline (2026-12-13) recorded 0 coding-agent requests through the lakelink-* services.
