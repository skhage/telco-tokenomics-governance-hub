# Scope Expansion: Lakelink Mobile Agentic Enterprise Control Plane

Status: approved by the CEO in an interactive session on 2026-12-08 (decision D-SCOPE-EXPANSION-AGENTIC, directive #11). Task codes start with `X`.
Company name: Lakelink Mobile. The constraints below still apply: no synthetic data, real Unity Gateway telemetry only, BUILT-IN FIRST, one app, every dashboard embeds Genie, tag `telco_project = tokenomics_governance_hub`, daily cadence cap.

## Why expand

Today the hub answers "which models cost what, and are they governed?" Tier-1 operators now ask a harder question: "can we run thousands of agents, MCP tools and skills safely, cheaply and in compliance?"

* Governance-first: TM Forum argues that agents act rather than predict, so operators need policy, audit and human oversight beyond MLOps/LLMOps ([Telecoms operators need a governance-first approach to AgenticOps](https://staging.inform.labs.tmforum.org/features-and-opinion/telecoms-operators-need-a-governance-first-approach-to-agenticops)).
* Runaway cost: Gartner names excessive token consumption and uncontrolled resource usage as agentic failure modes, and says every autonomous action needs an accountable human owner ([Agentic AI Governance Requires More Than Policies](https://www.gartner.com/en/articles/agentic-ai-infrastructure-governance)).
* Per-token pricing is no longer enough as a management metric; measure workflow cost against business outcome ([How to measure agentic AI ROI | McKinsey](https://www.mckinsey.com/capabilities/quantumblack/our-insights/cost-versus-value-managing-agentic-ai-system-performance)).
* Telco safety: hallucination, ambiguous intent or excessive privileges can cause unintended changes to provisioning, routing or billing ([GSMA Agentic AI for Telco whitepaper](https://www.gsma.com/solutions-and-impact/technologies/artificial-intelligence/wp-content/uploads/2025/06/Agentic-AI-for-Telco-Whitepaper-digital.pdf)).

The expanded story keeps the three pillars and adds a fourth:

| Pillar | Booth question | New capability |
| --- | --- | --- |
| 1. Waste found | Where do tokens burn without value? | Agent-run economics: loops, retries, reasoning share, cost per successful outcome |
| 2. Empowerment | What can more teams safely build? | Agent, MCP and skill catalog; telco benchmark proof (GSMA Open-Telco) |
| 3. Governance | Who can do what, and is it enforced? | MCP tool governance, agent identity, OWASP Agentic Top 10 coverage |
| 4. Trust and compliance (new) | Can we prove it to a regulator? | EU AI Act / NIST / ISO 42001 / CPNI / FCC evidence, with human-in-the-loop and a kill switch |

## Workstreams

### X1. Agent-run tokenomics (Waste)

Problem: a single agent task can make many model calls and tool calls, so cost per request hides cost per task. FinOps Foundation recommends cost per inference, per user and per successful outcome, reported as distributions ([AI FinOps Overview](https://www.finops.org/wg/finops-for-ai-overview/)). It lists per-agent token ceilings, retry-storm alerts and max-steps caps as controls for agent loops.
Build (built-in first): unified OpenTelemetry trace table in UC (`*_otel_spans`, MLflow tracing) joined to `system.ai_gateway.usage` on request id. Use Unity Gateway rate limits per principal/service as the circuit breaker.
KPIs (owned by @doc-sme as metric views): cost per agent run (p50/p90), steps per run, tool calls per run, retry-storm rate, runaway-run rate (runs over N steps or M tokens), reasoning-token share where the provider reports it, and cost per successful agent outcome.
Caveat: if the trace table is not set up for this metastore, @pm escalates to the CEO (metastore admin). No synthetic traces.

### X2. MCP and tool governance (Governance)

Problem: MCP widens the attack surface. Key risks are tool poisoning, prompt injection through tool output, confused deputy, over-privileged tokens, server sprawl, weak tool-call audit and rug-pull changes to tool definitions after approval ([MCP Security - OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/cheatsheets/MCP_Security_Cheat_Sheet.html); [CheatSheet - A Practical Guide for Securely Using Third-Party MCP Servers 1.0](https://genai.owasp.org/resource/cheatsheet-a-practical-guide-for-securely-using-third-party-mcp-servers-1-0/)).
Lakelink Mobile evidence: W30 already has 78,222 MCP tool calls (D-SCALE-CLAIMS).
Build (built-in first): UC MCP services (`system.ai` MCPs, Marketplace and external MCP services) are UC securables governed by EXECUTE grants and Unity Gateway policies, with tool restriction ([Databricks-provided MCPs](https://docs.databricks.com/aws/en/agents/mcp-tools/built-in-mcp-services/)).
Deliverables:
* MCP registry view: service, owner, auth type, tools, data classification, grantees, last-used, calls W30.
* Tool-definition snapshot and diff (rug-pull detector): a daily snapshot of each MCP service's tool list and schema hash, with changes flagged.
* Least-privilege report: callers with EXECUTE on MCP services they never call; any principal holding USE CONNECTION on MCP connections (should be none).
* Guardrail on tool output: a service policy in Log mode first, then enforce.

### X3. Agent, skill and identity catalog (Empowerment + Governance)

Problem: enterprises are converging on registries of agents, tools and skills with owner, version, approval and retirement ([Manage agents, tools and skills at scale with AWS Agent Registry](https://aws.amazon.com/blogs/machine-learning/manage-agents-tools-and-skills-at-scale-with-aws-agent-registry/)). They also want distinct, least-privilege, auditable non-human identities per agent ([Agents layer - AWS Prescriptive Guidance](https://docs.aws.amazon.com/prescriptive-guidance/latest/govern-architect-agentic-ai/agents-layer.html)). Skills (SKILL.md plus scripts) are becoming versioned, governed artifacts ([A2A protocol | Agent Registry | Google Cloud Documentation](https://docs.cloud.google.com/agent-registry/a2a-protocol)).
Build: catalog view over existing Databricks objects (model services, MCP services, Genie spaces, apps and their service principals, Agent Bricks agents, UC skills). Columns: owner, identity (SP), grants, policies attached, last activity, tokens W30. No new registry product.
KPIs: governed agent coverage (share of agent traffic through Unity Gateway with an owner and a policy), orphaned agents (no owner or no traffic in 30 days), and identity hygiene (agents running as a human user rather than an SP).

### X4. Telco-grade evaluation (Empowerment)

Problem: today's MLflow ticket benchmark ties at 1.00 and cannot separate models (D-S2-EXIT-CRITERIA). GSMA Open-Telco LLM Benchmarks (TeleQnA, TeleMath, 3GPP, TeleLogs) are the industry yardstick for domain vs frontier models ([Addressing the AI Accuracy Gap: Open-Telco LLM Benchmarks](https://www.gsma.com/solutions-and-impact/technologies/artificial-intelligence/open-telco-llm-benchmarks/); [README.md · GSMA/ot-full at main](https://huggingface.co/datasets/GSMA/ot-full/blob/main/README.md)).
Build: an MLflow evaluation of lakelink-telco, open and frontier on a sampled public GSMA subset (public benchmark data, not synthetic; check the license first), logging accuracy, latency and cost per task with sample size (CFO-Q-20261208-2). Add production monitoring scorers on real traces.
Booth claim follows the measurement only.

### X5. Trust and compliance evidence (new pillar 4)

Regulatory map, with sources:
* EU AI Act Article 50: people must be told they are interacting with an AI system (chatbots and agents) from 2 August 2026; most high-risk Annex III rules now apply from 2 December 2027 ([AI Act | Shaping Europe's digital future](https://digital-strategy.ec.europa.eu/en/policies/regulatory-framework-ai); [Transparency obligations under Article 50 of the AI Act](https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act)).
* GPAI providers have documentation duties from 2 August 2025, which matters for vendor diligence on frontier models ([General-purpose AI obligations under the AI Act](https://digital-strategy.ec.europa.eu/en/factpages/general-purpose-ai-obligations-under-ai-act)).
* NIST AI RMF and the Generative AI Profile (AI 600-1), plus a 2026 concept note for a critical-infrastructure profile ([AI Risk Management Framework | NIST](https://www.nist.gov/itl/ai-risk-management-framework)).
* ISO/IEC 42001, the auditable AI management system ([ISO/IEC 42001:2023 - AI management systems](https://www.iso.org/standard/42001)).
* FCC: AI-generated voices count as "artificial" voices under the TCPA ([FCC 24-17](https://docs.fcc.gov/public/attachments/FCC-24-17A1_Rcd.pdf)). Carriers must protect CPNI ([Privacy Complaints – FCC Complaints](https://consumercomplaints.fcc.gov/hc/en-us/articles/8824334151572-Privacy-Complaints)).
* OWASP Top 10 for Agentic Applications 2026: ASI01 Goal Hijack through ASI10 Rogue Agents ([Top 10 For Agentic Applications 2026](https://genai.owasp.org/top-10-for-agentic-applications-2026/)).

Deliverables:
* Control matrix (obligation, control, built-in feature, evidence query, status) published as Discover Page drafts.
* CPNI guardrail: a service policy that detects CPNI-like content (call detail records, account numbers) in prompts. Log mode first, measured on real traffic.
* AI disclosure banner in the app's Routing tab (Article 50 pattern).
* OWASP Agentic coverage: each ASI risk mapped to a Lakelink Mobile control and evidence, or to a declared gap.

### X6. FinOps maturity (Waste)

* FOCUS-aligned showback export view: model identity, cache status and requester attribution, the fields FinOps Foundation expects FOCUS AI to add ([AI FinOps Overview](https://www.finops.org/wg/finops-for-ai-overview/)).
* Prompt-cache economics: read vs write tokens and break-even per workflow ([Managing Amazon Bedrock costs end to end](https://aws.amazon.com/blogs/machine-learning/managing-amazon-bedrock-costs-end-to-end-a-playbook-for-finops-and-platform-teams/)).
* Semantic-cache candidates: the share of repeated or near-duplicate prompts, from inference tables where payload logging exists. Report candidates only; do not build a cache.
* Routing cascade: FinOps Foundation cites a 60-80% reduction for mixed workloads ([FinOps for AI: Tools & Services Considerations](https://www.finops.org/wg/finops-for-ai-tools-services-considerations/)). Label it REFERENCE, never MEASURED (D-SCALE-CLAIMS).

### X7. Resilience and human-in-the-loop (Governance)

* Cascading-failure drill (OWASP ASI08): show fallbacks absorbing a destination failure on real requests; count in `routing_information.attempts`.
* Fair-share rate limits per demo (plan 4C) as the anti-starvation control.
* Human-approval gate: for high-impact tool calls (e.g. a network change MCP tool), the app shows "held for approval". TM Forum describes holding actions for a human decision ([Building trust into every autonomous AI agent action](https://inform.tmforum.org/research-and-analysis/proofs-of-concept/building-trust-into-every-autonomous-ai-agent-action)).
* Kill switch: revoke EXECUTE on a model or MCP service, then show the next call is denied and logged. Restore it in the reset routine.

### X8. Sovereignty and sustainability (stretch)

* Data residency view: each destination tagged Databricks-hosted vs external provider, and region. Operators frame sovereign inference as a trust advantage ([Distributed inference: AI adds a new dimension at the edge](https://www.gsma.com/newsroom/article/distributed-inference-ai-adds-a-new-dimension-at-the-edge/)).
* Energy: no standard energy-per-token reporting exists yet ([Energy Implications of AI for Mobile Operators](https://www.gsma.com/solutions-and-impact/connectivity-for-good/external-affairs/gsma_resources/energy-implications-of-ai-for-mobile-operators/)). If shown at all, show only as ESTIMATE with a cited factor, or leave it out.

### X9. Telco outcome KPIs

Align outcome KPIs with TM Forum Autonomous Networks effectiveness indicators, which separate autonomy level from business value ([IG1256 Autonomous Network Effectiveness Indicators v3.2.0](https://www.tmforum.org/resources/standard/ig1256-autonomous-network-effectiveness-indicators-v3-2-0/)). Examples: cost per resolved ticket, cost per incident triaged, human-escalation rate. Each needs a real outcome signal from a workspace demo (network ops, revenue assurance) wired in S4. Without one, the KPI is a Page definition only.

## Open CEO decisions

1. Budgets: directive #10 says no budgets. Unity Gateway budgets are a built-in FinOps control, and AWS and FinOps Foundation list token ceilings as standard practice. Options: keep directive #10 as is; allow a token-ceiling rate limit only (not a $ budget); or allow one Unity Gateway budget on the demo services. Default until decided: rate limits only.
2. Unified trace table: a metastore admin sets it up once. It is needed for X1.
3. External benchmark data (GSMA subset): confirm that public benchmark data is allowed under "no synthetic data". The default reading is yes: it is real public data, not generated.

## Sequencing

The expansion does not displace the Sprint 2-4 critical path.
* Definition, research and read-only inventory tasks start now.
* Builds that change the dashboard or app wait for S2-QA-EXIT / S3-QA-EXIT.
* Booth surfaces are extended (Command Center pages, app tabs), never added. The 2-for-1 rule still applies.
