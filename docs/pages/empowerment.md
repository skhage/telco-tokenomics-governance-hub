<!-- PAGE-EMPOWERMENT | status: drafted (scheduled run 2026-12-11, @doc-sme, S1-DOC-KPI-EMPOWERMENT). Domain 'Lakelink Mobile' does not exist yet (D-DOMAIN); create as DRAFT in an interactive session. -->

**Domain:** Lakelink Mobile
**Title:** AI empowerment (governed model choice)
**Description:** How many models, model families and endpoints Lakelink Mobile teams can use through one governed Unity Gateway, measured on real traffic.
**Synonyms:** empowerment, model choice, multi-model adoption, pillar 2, governed model access

## Definition
AI empowerment is pillar 2 of the Lakelink Mobile AI Tokenomics and Model Governance Hub. It describes how much model choice teams actually have and use when every model call goes through one governed gateway (Unity Gateway), instead of each project wiring its own provider. It is measured from real gateway usage, not from plans or synthetic data.

## Business use
Empowerment balances the waste story: governance should widen safe model choice, not just cut cost. It shows that more projects are unlocked because many models, including telco-specific ones, are available behind one set of permissions, guardrails and usage logs.

## How it is measured
Metric view `cdm_tmforum.tokenomics.tokenomics_empowerment_metrics` (filter `in_booth_window_w30 = true`). Label: MEASURED W30: Nov 4 - Dec 3, 2026 (UTC).
* Distinct destination models (`distinct_destination_models`): 39 model names recorded by the gateway (one model can appear under two spellings).
* Model families in use (`model_families_in_use`): 7 (Llama, Claude, Qwen, GPT, GTE, BGE, Gemini).
* Gateway endpoints served (`gateway_endpoints_served`): 47; 44 served model requests (`model_endpoints_served`).
* Model inference requests (`model_request_count`): 531,666.
* MCP tool calls (`mcp_tool_call_count`): 78,222, shown as a separate count and never added to request denominators.
* Telco-specific model share (`telco_model_share`, rule v1): 0.00% in W30 (no model or endpoint name matched the rule in W30). Any telco-specific traffic after W30 is a LIVE figure (D-MV-W30-ONLY).
* Callable models: 73 system.ai models listed by GET /ai-gateway/v1/models (baseline 2026-12-03, D-SCOPE-REAL-USAGE); not yet in a metric view (pending S1-MODEL-CATALOG).
* Multi-model adoption (requesters using 3 or more models) is defined but not yet in a metric view; it needs an invoker-independent requester snapshot.

**SOURCE links:** https://docs.databricks.com/aws/en/ai-gateway/ ; https://www.finops.org/framework/technology-categories/ai/
**RELATED_ASSETS links:** cdm_tmforum.tokenomics.tokenomics_empowerment_metrics ; cdm_tmforum.tokenomics.tokenomics_w30_usage_agg ; cdm_tmforum.tokenomics.tokenomics_spend_metrics ; PAGE-MODEL-CATALOG ; PAGE-TELCO-SPECIFIC-MODEL ; PAGE-MODEL-SERVICE
