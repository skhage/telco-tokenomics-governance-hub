---
asset_code: PAGE-MCP-TOOL-CALL
title: MCP tool call
domain: domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b (Lakelink Wireless, label-only per D-DOMAIN)
page_id: 76af791d-8024-4d5d-8b06-3aaa36743701
state: DRAFT (created 2026-12-18 by @doc-sme, S1-DOC-PAGE-MCP-TOOL-CALL)
description: One request from an agent or app to a Lakelink Mobile Unity Gateway MCP service. It is counted on its own and carries no model tokens.
synonyms: MCP call; MCP service call; Tool call; MCP_SERVICE request; Model Context Protocol tool call
source_links: cdm_tmforum.tokenomics.tokenomics_w30_usage_agg; cdm_tmforum.tokenomics.tokenomics_mcp_registry_v; https://docs.databricks.com/aws/en/ai-gateway/; https://modelcontextprotocol.io/
related_links: cdm_tmforum.tokenomics.tokenomics_empowerment_metrics; cdm_tmforum.tokenomics.tokenomics_spend_metrics; PAGE-EMPOWERMENT; PAGE-MEASUREMENT-WINDOW
---

## Definition
An MCP tool call is one request that an agent or app sends to a Model Context Protocol (MCP) service governed by Lakelink Mobile's Unity Gateway. Unity Gateway records each call in `system.ai_gateway.usage` with `service_type = 'MCP_SERVICE'`. A tool call does not run a model, so it has no destination model and carries no input or output tokens.

## Business use
* **Empowerment.** It shows how much Lakelink Mobile agents use governed tools, separate from model inference.
* **Clean model KPIs.** Tool calls are left out of model request totals so they don't dilute model shares. In the W30 window, frontier share of all usage rows is 9.21%, and frontier share of model requests only is 10.56%. Booth surfaces use the model-requests figure.
* **Tool governance.** It feeds the MCP registry checks for owner, tool selectors, rate limits, EXECUTE grantees, least privilege (EXECUTE grantees with 0 calls), tool-name coverage and errors.

MEASURED W30 (Nov 4 - Dec 3, 2026 UTC):
* 78,222 MCP tool calls
* 14 of 47 registered MCP services had calls
* 0 tokens
* 91 error calls
* 2,104 calls with a tool name recorded (40 service-tool pairs seen)

## How it is measured
* KPI-MCP-TOOL-CALL-VOLUME is the `mcp_tool_call_count` measure in the metric view `cdm_tmforum.tokenomics.tokenomics_empowerment_metrics`. It is mirrored in `cdm_tmforum.tokenomics.tokenomics_spend_metrics`. The measure is SUM(request_count) where service_type = MCP_SERVICE, over the W30 snapshot `cdm_tmforum.tokenomics.tokenomics_w30_usage_agg`.
* Each MCP tool call is a separate count. It never enters the denominator of request-based KPIs: model requests use `model_request_count` and `frontier_share_model_requests`.
* Per-service detail (calls, tools, callers, errors, grants) comes from `cdm_tmforum.tokenomics.tokenomics_mcp_registry_v`.

## What is not measured
* **Authentication mode.** `auth_mode` is NULL on all 78,222 W30 MCP rows, and the Unity Catalog MCP services API exposes no auth field.
* **Connection grants.** The registry has no link from an MCP service to a connection, so USE CONNECTION grants on MCP connections are not checked.
* No Lakelink Mobile surface claims a full MCP authentication or connection-grant audit (decision D-MCP-AUTH-CONN-GAPS).
* Tool names are recorded on only 2,104 of the 78,222 calls.
