<!--
Discover Page mirror (Lakebase knowledge_assets asset_code PAGE-MODEL-EVALUATION, status created)
Page id: 23feac61-d385-486a-8975-e3965d6ed7d9 (DRAFT) in domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b (Lakelink Wireless, label-only per D-DOMAIN)
Owner role: @doc-sme | Tasks: S1-DOC-PAGES-CORE (2026-12-04), S2-DOC-WIRELESSGPT-CLAIM (revised 2026-12-19 to D-S2-EXIT-CRITERIA wording)
-->

# Model evaluation

**Domain:** Lakelink Wireless (label-only per D-DOMAIN; content says Lakelink Mobile)
**State:** DRAFT
**Description:** Scoring model outputs on a benchmark with MLflow to compare accuracy and latency across Lakelink Mobile model tiers.
**Synonyms:** MLflow evaluation; model comparison; benchmark

## Definition

Model evaluation is scoring model outputs on a benchmark with MLflow (`mlflow.genai.evaluate` with built-in scorers) to compare accuracy and latency across Lakelink Mobile model tiers (frontier, open, telco-specific and classifier).

## Business use

Shows where a cheaper or telco-specific model matches the frontier model and where it does not, which tells Lakelink Mobile which tasks can be routed away from the frontier tier. Measured claim from the Lakelink Model Comparison experiment (decision D-S2-EXIT-CRITERIA): WirelessGPT (lakelink-telco) matches frontier accuracy on telco ticket triage at lower latency; frontier wins network troubleshooting; open matches frontier on summarization.

Measured results (benchmark lakelink_mc_v1, runs of 2026-12-06):
* Ticket classification: accuracy 1.00 for frontier, open and telco; p50 latency 0.97 s frontier, 0.34 s open, 0.30 s telco.
* Network troubleshooting: accuracy 0.50 frontier, 0.125 open, 0.00 telco.
* General summarization: accuracy 1.00 for frontier, open and telco; p50 latency 1.09 s frontier, 0.58 s open.
* Harder ticket set hard_v2 (18 tickets, run model_comparison_chart_v2): frontier 1.00, telco 1.00, open 0.944, so the claim did not change.

## How it is measured

Accuracy (`eval_accuracy`) and latency p50/p99 (`eval_latency_p50_s`, `eval_latency_p99_s`) by `eval_tier` and `benchmark` in the metric view `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` (rows with `measurement_source = 'mlflow_eval'`), read from MLflow experiment 1540606843592252. These are point-in-time benchmark results, not W30 traffic. Eval cost per task is priced for the frontier tier only; open and telco tiers are UNPRICED (decision D-SCALE-CLAIMS), so no cost-ratio claim is made.

## Sources

* MLflow experiment 1540606843592252 'Lakelink Model Comparison' (run model_comparison_chart_v2 ce7b6dc3b41246ccb7a387dccaac8bbd)
* Decisions D-S2-EXIT-CRITERIA, D-SCALE-CLAIMS
* Project plan: resources/project_plan.md
