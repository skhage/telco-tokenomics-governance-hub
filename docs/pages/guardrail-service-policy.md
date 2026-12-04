<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-GUARDRAIL-SERVICE-POLICY)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Guardrail (service policy)

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** A Unity Gateway policy that checks each model request and response and masks, blocks or allows it.
**Synonyms:** guardrail; service policy; PII redaction; content filter; sensitive data detection; governance policy

## Definition

A guardrail is a Unity Gateway service policy attached to a model or MCP service that checks each request and response by content and caller and decides how it proceeds, for example masking PII or blocking restricted content. Built-in, custom and external (partner) policies exist.

## Business use

The guardrails demo shows a clean prompt passing, a fake SSN being redacted or blocked and a restricted-data request being denied (governance pillar).

## How it is measured

Policy violation and block rate in `cdm_tmforum.tokenomics.tokenomics_governance_metrics` (planned, task S3-DOC-MV-GOVERNANCE).

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/index/
* https://docs.databricks.com/aws/en/unity-gateway/concepts/
* Project plan: resources/project_plan.md

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_governance_metrics (planned)
* App lakelink-mobile-ai-hub, Guardrails tab (planned)
