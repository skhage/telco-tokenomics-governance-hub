<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-POLICY-VIOLATION)
Owner role: @doc-sme | Task: S3-DOC-MV-GOVERNANCE | Drafted: 2026-12-09
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Policy violation (guardrail)

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A model request that a Unity Gateway guardrail blocked or masked because it broke a Lakelink Mobile content or data rule.
**Synonyms:** policy violation; guardrail violation; policy violation rate; non-compliant request; governance breach; blocked request; redacted request

## Definition

A policy violation is a gateway request or response that a Unity Gateway service policy (guardrail) flagged and then blocked or masked, for example a prompt carrying a customer's SSN that is redacted before it reaches the model. The policy violation rate is violations divided by all gateway requests in the same period.

## Business use

Pillar 3 (governance) of the Lakelink Mobile AI hub: it shows that sensitive data and restricted content are stopped at the gateway, not after the fact. A rising rate on one service points to a team that needs prompt hygiene training or a tighter data classification rule.

## How it is measured

Measure `policy_violation_rate` (with `policy_blocked_requests`, `policy_masked_requests` and `policy_evaluated_requests`) in metric view `cdm_tmforum.tokenomics.tokenomics_governance_metrics`, from `service_policy_results` decisions in built-in `system.ai_gateway.usage`. MEASURED (W30, Nov 4 - Dec 3, 2026 UTC): 0 violations in 609,922 requests, because no guardrail decisions were recorded in that window. The rate fills in once guardrails run on Lakelink Mobile model services (S3-GUARDRAILS); show those figures with the LIVE label.

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/
* https://docs.databricks.com/aws/en/unity-gateway/concepts/
* https://www.nist.gov/itl/ai-risk-management-framework

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics
* cdm_tmforum.tokenomics.tokenomics_gov_request_outcomes_v
* Page: Guardrail (service policy)
* Page: Guardrail coverage
