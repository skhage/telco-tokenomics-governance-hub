<!--
Discover Page mirror (Lakebase knowledge_assets asset_code PAGE-TELCO-SPECIFIC-MODEL, status created)
Page id: cf7a9ed9-fe95-4731-89bc-b029c05d63f3 (DRAFT) in domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b (Lakelink Wireless, label-only per D-DOMAIN)
Owner role: @doc-sme | Tasks: S1-DOC-PAGES-CORE (2026-12-04), S2-DOC-WIRELESSGPT-CLAIM (mirror synced 2026-12-19 to the live Page)
-->

# Telco-specific model (WirelessGPT)

**Domain:** Lakelink Wireless (label-only per D-DOMAIN; content says Lakelink Mobile)
**State:** DRAFT
**Description:** A smaller model specialized for telecom tasks; WirelessGPT is Lakelink Mobile's telco model, served as lakelink-telco.
**Synonyms:** WirelessGPT; telco model; domain-specific model; lakelink-telco

## Definition

A telco-specific model is a smaller model specialized for telecom tasks through a telco system prompt or fine-tuning. In this demo WirelessGPT is Lakelink Mobile's telco-specialized model, served as the `lakelink-telco` model service.

## Business use

Shows that more use cases can run on a cheaper, domain-fit model available through the same governed gateway (empowerment pillar). Measured claim from the Lakelink Model Comparison experiment (decision D-S2-EXIT-CRITERIA): WirelessGPT (lakelink-telco) matches frontier accuracy on telco ticket triage at lower latency; frontier wins network troubleshooting; open matches frontier on summarization.

## How it is measured

Adoption (requests, tokens) in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` and accuracy vs cost per task in `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` from MLflow evaluations.

## Sources

* MLflow experiment 1540606843592252 'Lakelink Model Comparison'
* Decision D-S2-EXIT-CRITERIA
* Project plan: resources/project_plan.md
