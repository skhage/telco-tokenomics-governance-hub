<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-RATE-LIMITED-REQUEST)
Owner role: @doc-sme | Task: S3-DOC-MV-GOVERNANCE | Drafted: 2026-12-09
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Rate-limited request

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A gateway request rejected with HTTP 429 because a rate limit or upstream throttle was reached.
**Synonyms:** rate limited request; throttled request; HTTP 429; rate limit; token ceiling; rate-limited rate

## Definition

A rate-limited request is a Unity Gateway request rejected with HTTP 429 (too many requests). The 429 can come from a gateway rate limit (requests or tokens per minute on a service) or from upstream provider throttling; the usage table does not separate the two.

## Business use

Rate limits are Lakelink Mobile's default spend control (token ceilings instead of budgets, D-SCOPE-EXPANSION-AGENTIC). The rate-limited rate shows how often callers hit a ceiling, and with permission denials and guardrail blocks it makes up the governance rejection rate.

## How it is measured

Measures `rate_limited_rate`, `rate_limited_requests` and `governance_rejection_rate` in metric view `cdm_tmforum.tokenomics.tokenomics_governance_metrics`, from status codes in built-in `system.ai_gateway.usage`. MEASURED (W30): 7,982 of 609,922 requests (1.309%) returned 429; governance rejection rate (guardrail block + 401/403 + 429) was 1.311%. No rate limits were configured on the Lakelink Mobile model services at the X0 inventory (2026-12-09), so W30 429s are not evidence of a Lakelink Mobile limit.

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/
* https://docs.databricks.com/aws/en/unity-gateway/concepts/

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics
* cdm_tmforum.tokenomics.tokenomics_gov_request_outcomes_v
* Page: Guardrail (service policy)
