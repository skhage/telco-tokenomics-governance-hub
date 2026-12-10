<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-GUARDRAIL-COVERAGE)
Owner role: @doc-sme | Task: S3-DOC-MV-GOVERNANCE | Drafted: 2026-12-09
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Guardrail coverage

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Share of Unity Gateway services with traffic that have at least one guardrail (service policy) configured.
**Synonyms:** guardrail coverage; guarded services; service policy coverage; policy coverage rate

## Definition

Guardrail coverage is the number of Unity Gateway services that had at least one service policy (guardrail) configured on their requests, divided by the number of services that received traffic in the same period. Configured is not the same as enforced: a covered service may still record no guardrail decisions.

## Business use

Shows how much of Lakelink Mobile's AI traffic runs behind a guardrail at all, and which services still need one before they handle customer or network data. It is the coverage view; policy violation rate is the outcome view.

## How it is measured

Measures `guardrail_coverage_rate`, `services_with_guardrails` and `services_observed` in metric view `cdm_tmforum.tokenomics.tokenomics_governance_metrics`, from `model_metadata.config.service_policies` in built-in `system.ai_gateway.usage` (services counted by hashed name, never shown). MEASURED (W30): 9 of 61 services with traffic had a guardrail configured (14.8%). LIVE (Dec 4 - 9, 2026 UTC, as of 2026-12-09): 2 of 32 services; never add LIVE to W30.

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/
* https://docs.databricks.com/aws/en/unity-gateway/concepts/

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics
* Page: Guardrail (service policy)
* Page: Policy violation (guardrail)
