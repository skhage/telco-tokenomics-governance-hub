# Trust and compliance control matrix

> Demo control mapping for Lakelink Mobile. Not legal advice and not a compliance attestation. Evidence as of 2026-12-26 (X5-DOC-CONTROL-MATRIX).

**Domain:** Lakelink Wireless (domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b, D-DOMAIN label exception) | **State:** DRAFT | **Page:** pages/c8541b2d-126b-4df1-874e-73eb900c062f
**Description:** Demo mapping of Lakelink Mobile AI obligations to controls, built-in features, evidence queries and MET / PARTIAL / GAP status.
**Synonyms:** control matrix; compliance matrix; trust pillar; pillar 4; regulatory evidence map

Framework Pages (DRAFT, same domain): EU AI Act obligations (Article 50 and GPAI) pages/16ca01ad-3665-4d41-b736-947a81e83747; NIST AI RMF and Generative AI Profile (AI 600-1) pages/f84f7011-b7fb-4580-ae64-98be4db453c5; ISO/IEC 42001 AI management system pages/506607f9-96a7-4767-a33d-98c60fc01628; Customer proprietary network information (CPNI) pages/b0e639cc-912a-4ddb-940a-369bd61b41c8; TCPA artificial voice (AI-generated voices) pages/9f9bd5b7-e22d-49ef-b5db-3e0dc91ab580; OWASP Top 10 for Agentic Applications 2026 pages/4338ed62-2abf-4b89-aeec-f803cb24b76c.

## Definition
The control matrix maps each obligation the Lakelink Mobile AI hub tracks (EU AI Act, NIST AI RMF and AI 600-1, ISO/IEC 42001, FCC CPNI, FCC TCPA AI voices, OWASP Top 10 for Agentic Applications 2026) to a control, the Databricks built-in feature that implements it, an evidence query and a status. MET = control in place with evidence; PARTIAL = control exists but scope or verification is incomplete; GAP = no control.

## Business use
Pillar 4 (Trust and compliance) of the booth story: answers "Can we prove it to a regulator?" with evidence from real Unity Gateway telemetry, not claims.

## How it is measured
Status is assessed per row from the evidence queries below. Guardrail verdicts and rate-limit hits come from `system.ai_gateway.usage`; guardrail coverage and policy violation rate are KPIs in metric view `cdm_tmforum.tokenomics.tokenomics_governance_metrics`; runaway runs in `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics`.

Summary: regulatory rows 1 MET (rate limits), 6 PARTIAL, 2 GAP; OWASP ASI01-ASI10 6 PARTIAL, 4 GAP.

## Regulatory controls
| Obligation | Source | Control | Built-in feature | Evidence | Status |
| --- | --- | --- | --- | --- | --- |
| Art. 50: tell people they are interacting with an AI system (applies from 2 Aug 2026) | [EU AI Act](https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act) | Disclosure banner on both app tabs + per-response "AI-generated / Model: <served_model>" label (X5-APP-AI-DISCLOSURE) | None built-in; custom HTML in the one Databricks App lakelink-mobile-ai-hub | App deployment 01f1f96216ff (2026-12-16, SUCCEEDED): banner x1, label calls x2 in deployed static/index.html | PARTIAL - deployed; 10-ft render and screen-reader check not yet verified (@designer) |
| GPAI provider documentation (from 2 Aug 2025): deployer-side vendor diligence on frontier models | [EU AI Act](https://digital-strategy.ec.europa.eu/en/factpages/general-purpose-ai-obligations-under-ai-act) | Record provider, model card / documentation link per Lakelink Mobile model service | UC comments and tags on model services | No provider-documentation field or tag exists on the 5 lakelink-* services | GAP - filed DOC-DP-GPAI-PROVIDER-DOCS-20261226 |
| GOVERN: accountable owners and access for AI systems | [NIST AI RMF](https://www.nist.gov/itl/ai-risk-management-framework) | Owner + EXECUTE grants per model/MCP service; registry view | UC ownership, EXECUTE grants, tokenomics_mcp_registry_v | tokenomics_mcp_registry_v: 47 MCP services, grants read for 47/47; 139 user/SP EXECUTE holders with 0 W30 calls | PARTIAL - least-privilege not remediated; agent catalog (X3-DE-AGENT-CATALOG-VIEW) open |
| MEASURE: evaluate model performance with stated uncertainty | [NIST AI RMF](https://www.nist.gov/itl/ai-risk-management-framework) | MLflow GSMA Open-Telco evaluation of frontier / open / telco tiers | MLflow evaluation runs | X4-ML-GSMA-EVAL: TeleQnA n=50 and 3GPP n=30 per tier with Wilson 95% CI; TeleLogs protocol invalid | PARTIAL - production monitoring scorers not yet in place |
| MANAGE: limit runaway or excessive resource use | [NIST AI RMF](https://www.nist.gov/itl/ai-risk-management-framework) | Per-principal rate limits as circuit breaker; runaway-run thresholds (D-AGENT-RUN-THRESHOLDS) | Unity Gateway rate limits; metric view tokenomics_agent_run_metrics | 2x HTTP 429 at 2026-12-24 14:29 UTC on lakelink-default-route, both rows in system.ai_gateway.usage | MET for rate limits; kill switch (X7-ML-KILL-SWITCH) open |
| GAI risks: data privacy and information security (PII leakage, jailbreak) | [NIST AI 600-1](https://www.nist.gov/publications/artificial-intelligence-risk-management-framework-generative-artificial-intelligence) | Service policies lakelink-block-card-ssn, lakelink-redact-contact-pii, lakelink-block-jailbreak, lakelink-block-unsafe-content on lakelink-optimized-route | Unity Gateway service policies (guardrails) | Policy verdicts since 2026-12-14 14:20 UTC: block-card-ssn 3 deny / 9 allow; redact-contact-pii 2 transformed / 7 allow; block-jailbreak 3 deny / 6 allow; block-unsafe-content 6 allow | PARTIAL - enforced on optimized-route only |
| AI management system: documented policy, roles, decisions and records | [ISO/IEC 42001](https://www.iso.org/standard/42001) | Decision log (Lakebase decisions, ceo_directives), KPI/concept registry (knowledge_assets), audit trail | system.access.audit, UC lineage, Lakebase task board | Lakebase decisions + active ceo_directives; system.access.audit has unityCatalog events in the last 7 days | PARTIAL - demo records only; no certified AIMS, no management review cycle |
| Carriers must protect customer proprietary network information | [FCC CPNI](https://consumercomplaints.fcc.gov/hc/en-us/articles/8824334151572-Privacy-Complaints) | CPNI LLM-judge service policy lakelink-log-cpni on all 5 Lakelink Mobile services; enforce on optimized-route per D-CPNI-ENFORCE | Unity Gateway service policy (system.ai.invoke_llm_judge) | lakelink-log-cpni since 2026-12-14 14:20 UTC: 31 deny / 186 allow verdicts (Log mode, not blocking) | PARTIAL - still Log mode; X5-ML-CPNI-ENFORCE-SWITCH open |
| AI-generated voices count as "artificial" voices under the TCPA (FCC 24-17) | [FCC TCPA](https://docs.fcc.gov/public/attachments/FCC-24-17A1_Rcd.pdf) | None - the demo has no voice or outbound-calling channel | n/a | No voice endpoint among Lakelink Mobile services | GAP - out of demo scope; declared, not built |

## OWASP Top 10 for Agentic Applications 2026 ([source](https://genai.owasp.org/top-10-for-agentic-applications-2026/))
| OWASP risk | Lakelink Mobile control | Evidence | Status |
| --- | --- | --- | --- |
| ASI01 Agent Goal Hijack | lakelink-block-jailbreak (enforced, optimized-route); tool-output injection policy | block-jailbreak 3 deny since 2026-12-14 | PARTIAL - X2-ML-TOOL-OUTPUT-POLICY open |
| ASI02 Tool Misuse & Exploitation | EXECUTE grants and tool selectors on UC MCP services | tokenomics_mcp_registry_v: 14 MCP services with include_tool_selectors | PARTIAL - human-approval gate X7-APP-HITL-GATE open |
| ASI03 Identity & Privilege Abuse | EXECUTE grants; identity hygiene KPI | 139 EXECUTE holders with 0 W30 calls | PARTIAL - X3-DOC-KPI-CATALOG open |
| ASI04 Agentic Supply Chain Vulnerabilities | Daily MCP tool-definition snapshot and diff (rug-pull) | Not built | GAP - X2-DE-TOOL-SNAPSHOT open |
| ASI05 Unexpected Code Execution (RCE) | None in demo | None | GAP |
| ASI06 Memory & Context Poisoning | None in demo | None | GAP |
| ASI07 Insecure Inter-Agent Communication | None in demo | None | GAP |
| ASI08 Cascading Failures | Rate limits; fallback drill | 2x 429 on 2026-12-24 | PARTIAL - X7-ML-KILL-SWITCH drill open |
| ASI09 Human-Agent Trust Exploitation | AI disclosure banner + model label | App deployment 01f1f96216ff | PARTIAL - HITL gate open |
| ASI10 Rogue Agents | Runaway thresholds + rate limits; kill switch | tokenomics_agent_run_metrics; 429 evidence | PARTIAL - kill switch open |

## Evidence queries
* Guardrail verdicts: `SELECT sp.name, sp.decision, count(*) FROM system.ai_gateway.usage u LATERAL VIEW explode(u.model_metadata.gateway_feature_results.service_policies) t AS sp WHERE u.endpoint_name LIKE 'cdm_tmforum.tokenomics.lakelink-%' AND u.event_time >= '2026-12-14T14:20:00Z' GROUP BY ALL`
* Rate-limit hits: `SELECT event_time, status_code FROM system.ai_gateway.usage WHERE endpoint_name LIKE 'cdm_tmforum.tokenomics.lakelink-%' AND status_code = 429`
* MCP grants and unused EXECUTE: `SELECT * FROM cdm_tmforum.tokenomics.tokenomics_mcp_registry_v`

## Links (added on the Pages 2026-12-26)
**SOURCE:** EU Commission AI Act, Art. 50 FAQ and guidelines, GPAI factpage; NIST AI RMF, AI 600-1, critical-infrastructure concept note; ISO/IEC 42001; FCC CPNI; FCC 24-17; OWASP Agentic Top 10 2026.
**RELATED_ASSETS:** cdm_tmforum.tokenomics.tokenomics_governance_metrics; cdm_tmforum.tokenomics.tokenomics_agent_run_metrics; cdm_tmforum.tokenomics.tokenomics_mcp_registry_v; app lakelink-mobile-ai-hub; Pages: Guardrail (service policy), Guardrail coverage, Policy violation (guardrail), EXECUTE grant on a model, Column mask, Runaway agent run.
