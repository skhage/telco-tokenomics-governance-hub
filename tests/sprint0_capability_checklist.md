# Lakelink Mobile AI Tokenomics and Model Governance Hub: Sprint 0 Capability Checklist and Fallback Map

Owner: @qa (task S0-QA-CHECKLIST). Compiled 2026-12-03 from the S0-CAP-* task evidence and re-checked live by @qa in this run.

## Sprint 0 exit verdict

**PASS with one open gap.** All 7 plan capabilities are confirmed, so no plan fallback is needed. One gap remains: the governed tag value `telco_project = tokenomics_governance_hub` is not allowed yet (S0-HUMAN-TAG-VALUE, needs a human). It does not block Sprint 1 builds. It does block the tagging mandate.

## Capability checklist

| # | Capability | Status | Source task | @qa live re-check (2026-12-03) | Fallback used |
| --- | --- | --- | --- | --- | --- |
| 1 | Catalog/schema creation | CONFIRMED | S0-CAP-UC (@data-planner) | Schemas `cdm_tmforum.tokenomics`, `shared_inference`, `common` exist with comments (240/166/118 chars). 8 managed tables exist (models, inference_requests, cost_allocations, model_evaluations, teams, governance_policies, org_hierarchy, gateway_logs) | None |
| 2 | Model serving endpoint creation | CONFIRMED | S0-CAP-SERVING (@ml-engineer) | 255 endpoints visible. No `lakelink-*` endpoints yet, so no name collisions. FMAPI smoke tests OK: databricks-gpt-5 0.76s, llama-3-3-70b 0.43s, llama-3-1-8b 0.25s | Frontier model = databricks-gpt-5 through FMAPI (D-FRONTIER-FALLBACK), because no GPT-4o key is confirmed |
| 3 | AI Gateway routes | CONFIRMED | S0-CAP-SERVING | hybrid-inference-gw READY with ai_gateway config and traffic split onprem-gpu-custom 80 / cloud-burst-claude 20. ra-llm-gateway and resilience-agent-gateway READY | None (simulated Python routing not needed) |
| 4 | Genie Space creation | CONFIRMED | S0-CAP-GENIE-DASH (@data-analyst) | Probe space 01f1ef27b53110189cf3b38ccb29c330 still readable | None |
| 5 | Lakeview dashboard creation | CONFIRMED | S0-CAP-GENIE-DASH | Probe dashboard 01f1ef27b55318079984aa27f87be70d is ACTIVE. Embedded Genie override persisted (per task evidence) | None |
| 6 | MLflow experiment creation | CONFIRMED | S0-CAP-MLFLOW (@ml-engineer) | mlflow.search_experiments works. 'Lakelink Model Comparison' not created yet (expected, S2-MLFLOW-EXP) | None |
| 7 | Databricks App deployment | CONFIRMED | S0-CAP-APPS (@app-developer) | GET /api/2.0/apps returns 200 (first page of 50 checked). No tokenomics app on that page | None (notebook widgets not needed) |
| 8 | UC governed tagging (project mandate) | **GAP** | S0-CAP-UC / S0-HUMAN-TAG-VALUE | `telco_project` policy has 46 allowed values. `tokenomics_governance_hub` is not one of them. 0 schema tags and 0 table tags on the 3 project schemas | Proceed untagged. @data-planner backfills tags when the value is added |

## Fallback map (plan vs. actual)

| Capability | Plan fallback if unavailable | Needed? |
| --- | --- | --- |
| Schema creation | Existing sandbox schema | No |
| Model serving endpoints | FMAPI pay-per-token only | Partly: frontier served by databricks-gpt-5 through FMAPI instead of GPT-4o (D-FRONTIER-FALLBACK) |
| AI Gateway routes | Simulate routing with a Python function | No |
| Genie Space | Dashboard filters as self-service | No |
| Databricks Apps | Notebook widgets | No |
| Governed tag value (project-specific) | Build untagged, tag later | Yes, until S0-HUMAN-TAG-VALUE is done |

## Endpoint plan carried into Sprint 1 (from S0-CAP-SERVING)

* lakelink-frontier -> databricks-gpt-5
* lakelink-open -> databricks-meta-llama-3-3-70b-instruct
* lakelink-telco (WirelessGPT) -> databricks-meta-llama-3-1-8b-instruct + Lakelink Mobile telco system prompt
* lakelink-classifier -> custom sklearn pyfunc `cdm_tmforum.tokenomics.tokenomics_task_classifier`
* Gateway logs -> `cdm_tmforum.shared_inference.gateway_logs`

## Open items found at Sprint 0 exit

* S0-HUMAN-TAG-VALUE (human): add `tokenomics_governance_hub` to the `telco_project` tag policy.
* Probe cleanup: the Genie space and dashboard probes still exist. The asset_ledger has 2 'created' rows and 0 'removed' rows, so asset_ledger_balance = -4. Remediation filed to @data-analyst (S0-QA-PROBE-CLEANUP).
* Sprint 1 tables exist but are empty. Data generation is pending (S1-SYNTH-DATA).
