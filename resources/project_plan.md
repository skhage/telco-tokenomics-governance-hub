# Lakelink Wireless AI Tokenomics Demo: Project Plan

## Overview

Build a working demo of an AI Tokenomics FinOps and Model Governance Hub for Lakelink Wireless, a fictitious tier-1 mobile provider running 600+ AI models and processing 40B+ tokens per day. The demo runs on a Databricks workspace with real AI Gateway endpoints and integrates with other Lakelink demos in the same workspace.

The demo tells one story: Lakelink's developers default to the most expensive model 85% of the time, and this platform finds the waste, fixes the routing, and governs the whole stack.

### Development model

This project is built primarily by an agent swarm. Each sprint produces a shippable increment. A human reviewer validates exit criteria at the end of each sprint before the swarm proceeds. Sprints are not calendar-bound; they complete when exit criteria are met.

### Agent responsibilities

- Data generation agent: creates schemas, generates synthetic data, runs validation queries
- Serving agent: creates model serving endpoints and AI Gateway routes, tests connectivity
- Dashboard agent: builds Lakeview dashboards, tunes chart types and layout
- Genie agent: creates and configures Genie Spaces, writes instructions, pre-warms cache
- MLflow agent: creates experiments, logs evaluation runs, generates comparison charts
- App agent: builds the routing demo app and guardrails notebook cells
- Integration agent: wires cross-demo gateway traffic, builds the landing page
- QA agent: runs validation queries, soak tests, and failure-mode checks after each sprint

Agents can run in parallel within a sprint when their tasks have no dependencies. The dependency graph is noted in each sprint.

## Workspace and Schema Layout

`<catalog>`  
`├── tokenomics/ -- This demo's tables`  
`├── shared_inference/ -- AI Gateway logs (all demos write, Tokenomics reads)`  
`├── common/ -- Shared reference data (org hierarchy, cost centers)`  
`├── network_ops/ -- Network automation demo (if present)`  
`├── customer_360/ -- Customer experience demo (if present)`  
`└── revenue_assurance/ -- Revenue assurance demo (if present)`

Naming convention: prefix all Tokenomics objects with `tokenomics_` to avoid collisions.

## Sprint 0: Environment Validation

Goal: confirm the workspace supports everything the demo needs before building anything.

Tasks (run in parallel):

- Confirm catalog and schema creation privileges
- Confirm model serving endpoint creation privileges
- Confirm AI Gateway route creation privileges
- Confirm Genie Space creation privileges
- Confirm Lakeview dashboard creation privileges
- Confirm MLflow experiment creation privileges
- Confirm Databricks App deployment privileges (if available)

Exit criteria: a checklist of confirmed capabilities and documented fallbacks for anything unavailable.

Fallback map:

|   |   |
|---|---|
|Capability|If unavailable|
|Schema creation|Use an existing sandbox schema|
|Model serving endpoints|Use Foundation Model API pay-per-token endpoints only|
|AI Gateway routes|Simulate routing with a Python function|
|Genie Space|Use dashboard filters as the self-service layer|
|Databricks Apps|Use notebook widgets instead|

## Sprint 1: Data Foundation

Goal: all tables exist with realistic synthetic data. The 85% frontier model skew is verifiable.

Dependencies: Sprint 0 complete.

Parallel tracks:

- Data generation agent: create schemas, generate all 7 tables
- Serving agent: create 4 model serving endpoints (can run in parallel with data gen)

### 1A. Schema and table creation (Data generation agent)

- Create the `tokenomics`, `shared_inference`, and `common` schemas
- Create all tables as managed Delta tables

### 1B. Synthetic data generation (Data generation agent)

Build a PySpark notebook that generates:

|   |   |   |
|---|---|---|
|Table|Rows|Key distributions|
|`tokenomics.models`|50|8 frontier, 15 open weight, 12 telco specialized, 15 conventional ML|
|`tokenomics.inference_requests`|1,000,000|85% frontier model skew; cost spike for network_ops in week 3; accuracy drift for WirelessGPT (Lakelink's telco model) in week 6|
|`tokenomics.cost_allocations`|1,000,000|1:1 with inference_requests, attributed to 12 teams|
|`tokenomics.model_evaluations`|500|Weekly evals over 90 days; WirelessGPT beats frontier on telco tasks|
|`tokenomics.teams`|12|network_ops, customer_care, fraud, marketing, billing, field_ops, spectrum_planning, security, hr, finance, engineering, executive|
|`tokenomics.governance_policies`|20|Data classification rules mapping to allowed model types|
|`common.org_hierarchy`|50|Team-to-business-unit-to-cost-center mapping|

### 1C. AI Gateway endpoints (Serving agent)

Create 4 model serving endpoints:

|   |   |   |
|---|---|---|
|Endpoint name|Model|Role in demo|
|`lakelink-frontier`|GPT-4o via external model|The expensive default|
|`lakelink-open`|Llama 3.1 70B or DBRX via Foundation Model API|The cheaper alternative|
|`lakelink-telco`|Llama 3.1 8B with a telco system prompt (or fine-tuned small model)|Lakelink's "WirelessGPT" equivalent|
|`lakelink-classifier`|Custom model serving endpoint with a scikit-learn classifier|Conventional ML replacement|

Create AI Gateway routes:

- `default-route`: sends everything to `lakelink-frontier` (the "before" state)
- `optimized-route`: routes by task type (classification to classifier, telco-domain to telco, general to open, complex reasoning to frontier)

Configure the gateway to log all requests to `shared_inference.gateway_logs`.

### Sprint 1 exit criteria (QA agent validates)

- All tables populated, row counts verified
- The 85% skew confirmed with a validation query
- All 4 endpoints responding to test requests
- Both gateway routes functional
- Logs appearing in `shared_inference.gateway_logs`

## Sprint 2: Analytics and Evaluation

Goal: the dashboard, Genie Space, and MLflow experiment are functional. A human can explore the data visually and conversationally.

Dependencies: Sprint 1 complete (tables and endpoints exist).

Parallel tracks (all three agents run simultaneously):

- Dashboard agent: build the Lakeview dashboard
- Genie agent: create and configure the Genie Space
- MLflow agent: create the model comparison experiment

### 2A. Lakeview dashboard (Dashboard agent)

Build a 6-tile dashboard called "Lakelink AI FinOps Command Center":

|   |   |   |   |
|---|---|---|---|
|Tile|Chart type|Data source|Purpose|
|Daily token spend trend|Line chart|`tokenomics.inference_requests`|Shows spend growth over 90 days|
|Spend by model type|Stacked bar|`tokenomics.inference_requests` joined to `tokenomics.models`|The 85/15 split (red frontier, green open/telco/ML)|
|Top 10 teams by spend|Horizontal bar|`tokenomics.cost_allocations` joined to `tokenomics.teams`|Identifies the biggest spenders|
|Routing optimization opportunity|Waterfall|`tokenomics.inference_requests` (actual vs optimal cost)|Shows $75M savings by task type|
|Model accuracy on telco tasks|Grouped bar|`tokenomics.model_evaluations`|WirelessGPT beats frontier on telco classification|
|Live inference (last 5 min)|Table|`shared_inference.gateway_logs`|Real-time traffic from all demos|

Design for readability at 10 feet (booth attract screen). No axis labels longer than 3 words. The stacked bar's color contrast should be visible from across an aisle.

### 2B. Genie Space (Genie agent)

Create a Genie Space called "Lakelink AI FinOps" with these tables:

- `tokenomics.inference_requests`
- `tokenomics.cost_allocations`
- `tokenomics.models`
- `tokenomics.teams`
- `tokenomics.model_evaluations`
- `shared_inference.gateway_logs`

Pre-warm with these questions:

- "What did network ops spend on frontier models last month?"
- "Which teams are over budget this month?"
- "Show me which tasks could switch to WirelessGPT and save money"
- "What is WirelessGPT's accuracy trend on telco classification?"
- "How much did we spend on AI yesterday across all teams?"
- "Which models have the highest cost per task for classification?"

Add instructions: "This space answers questions about Lakelink Wireless's AI inference costs, model usage, and governance. 'WirelessGPT' is Lakelink's telco-specialized open model. The 'frontier' tier includes GPT-4 class models. The 'open' tier includes Llama and DBRX. Teams have monthly token budgets stored in the teams table."

### 2C. MLflow experiment (MLflow agent)

Create an experiment called "Lakelink Model Comparison" with logged runs comparing:

- GPT-4o (frontier)
- Llama 3.1 70B (open)
- WirelessGPT (telco-specialized)
- Lakelink Classifier (conventional ML)

On 3 benchmarks:

- Telco ticket classification (WirelessGPT wins)
- Network troubleshooting Q&A (frontier wins)
- General summarization (open model is comparable to frontier at 1/10th cost)

Log accuracy, latency_p50, latency_p99, cost_per_task for each.

### Sprint 2 exit criteria (QA agent validates)

- All 6 dashboard tiles rendering, live tile refreshing, dashboard loads in under 3 seconds
- All 6 pre-warmed Genie Space questions returning correct answers, cache hot
- MLflow experiment visible, comparison chart showing WirelessGPT winning on telco tasks

## Sprint 3: Interactive Layer

Goal: a visitor can send a live prompt through the gateway, see the routing decision, and watch guardrails block unsafe requests.

Dependencies: Sprint 1 complete (endpoints exist). Can run in parallel with Sprint 2 if agents are available.

Parallel tracks:

- App agent: build the routing demo app and guardrails notebook
- Data generation agent: build the governance policy violation query

### 3A. Routing demo app (App agent)

Build a simple Databricks App or notebook widget with:

- A text input box for a prompt
- A dropdown to select routing mode ("Default" or "Optimized")
- A "Send" button
- Output panel showing: response text, model selected, input/output tokens, latency, cost, and whether the gateway overrode the default

The app sends the prompt through the AI Gateway and displays the routing decision. In "Default" mode, everything goes to frontier. In "Optimized" mode, the gateway routes intelligently.

### 3B. Guardrails demo (App agent)

Configure the AI Gateway with:

- PII detection: block or redact prompts containing SSN patterns, credit card numbers
- Content filtering: block prompts requesting network topology or customer account details without proper classification headers

Build a notebook cell that demonstrates:

- A clean prompt going through successfully
- A prompt with a fake SSN getting blocked/redacted
- A prompt requesting restricted data getting denied

### 3C. Governance policy query (Data generation agent)

Build a notebook cell or dashboard tile that runs:

`SELECT r.request_id, r.requesting_team, m.model_name, m.model_type,`  
`gp.data_classification, gp.enforcement_mode,`  
`CASE WHEN m.model_type NOT IN (`  
`SELECT EXPLODE(allowed_model_types) FROM tokenomics.governance_policies`  
`WHERE data_classification = 'restricted'`  
`) THEN 'VIOLATION' ELSE 'COMPLIANT' END as status`  
`FROM tokenomics.inference_requests r`  
`JOIN tokenomics.models m ON r.model_id = m.model_id`  
`CROSS JOIN tokenomics.governance_policies gp`  
`WHERE gp.data_classification = 'restricted'`  
`AND status = 'VIOLATION'`  
`LIMIT 50`

### Sprint 3 exit criteria (QA agent validates)

- Routing app functional, round-trip under 5 seconds, routing metadata displayed correctly
- All 3 guardrail scenarios working reliably
- Governance query returns realistic violations, results are visually clear

## Sprint 4: Cross-Demo Integration

Goal: other demos in the workspace feed real inference traffic through the shared AI Gateway, and the Tokenomics dashboard becomes the meta-layer for the entire booth.

Dependencies: Sprints 1-3 complete. Other demos must exist in the workspace.

Parallel tracks:

- Integration agent: wire other demos to the gateway, build the landing page
- QA agent: run the soak test

### 4A. Wire other demos to the gateway (Integration agent)

For each other demo in the workspace (network ops, customer 360, revenue assurance):

- Update their model calls to route through the shared AI Gateway endpoints
- Add an `x-demo-team` header identifying the source demo
- Verify their requests appear in `shared_inference.gateway_logs`

### 4B. Landing page dashboard (Integration agent)

Build a single Lakeview dashboard that serves as the booth home screen:

- Top row: 3-4 cards, one per demo, each with a name and one-line description
- Bottom row: the Tokenomics "live inference" tiles showing real-time traffic from all demos

### 4C. End-to-end soak test (QA agent)

Run all demos simultaneously for 30 minutes. Verify:

- No demo breaks another demo's tables or endpoints
- The Tokenomics dashboard shows traffic from all demos
- The Genie Space can answer questions about cross-demo inference
- Rate limits prevent one demo from starving the others
- The dashboard loads in under 3 seconds under concurrent use

### Sprint 4 exit criteria

- Cross-demo traffic visible in the Tokenomics dashboard
- Landing page functional
- 30-minute soak test passes with no errors

## Sprint 5: Hardening and Rehearsal

Goal: the demo is reliable under adverse conditions and the team can deliver it cold.

Dependencies: Sprints 1-4 complete.

### 5A. Reliability (QA agent)

- Set model serving endpoint auto-termination to 4+ hours
- Pre-compute all dashboard queries and cache results
- Take screenshots of every screen as a backup slide deck
- Build a "reset" notebook that regenerates synthetic data and restores the demo to starting state
- Test on a mobile hotspot (not venue wifi)
- Simulate endpoint cold starts and verify recovery time
- Simulate wifi failure and verify backup slide deck covers the full narrative

### 5B. Practice runs (Human)

- Run the 90-second walk-up demo 10 times
- Run the 5-minute deep dive 5 times
- Practice the cross-demo narrative 3 times
- Time each run and trim anything over budget

### 5C. Documentation (QA agent)

- Write a one-page cheat sheet for booth staff (key talking points, which tabs to have open, recovery steps)
- Document the reset procedure
- List all endpoint names, schema locations, and dashboard URLs

### Sprint 5 exit criteria

- Reset notebook tested and working
- Backup screenshots complete
- All practice runs timed and within budget
- Cheat sheet reviewed by a human

## Sprint Dependency Graph

`Sprint 0 (Environment Validation)`  
`│`  
`▼`  
`Sprint 1 (Data Foundation)`  
`│`  
`├──────────────────┐`  
`▼ ▼`  
`Sprint 2 (Analytics) Sprint 3 (Interactive)`  
`│ │`  
`└──────┬───────────┘`  
`▼`  
`Sprint 4 (Integration)`  
`│`  
`▼`  
`Sprint 5 (Hardening)`

Sprints 2 and 3 can run in parallel. Everything else is sequential.

## Risks and Mitigations

|   |   |
|---|---|
|Risk|Mitigation|
|Schema creation denied|Test in Sprint 0. Fall back to an existing sandbox schema.|
|AI Gateway endpoint creation fails|Test in Sprint 0. Fall back to simulated routing (Python function).|
|Venue wifi unreliable|Use a mobile hotspot as primary internet.|
|Model serving endpoint cold starts|Keep endpoints warm all day. Restart during lunch.|
|Another demo drops a shared table|Use append-only writes to shared_inference. No demo deletes from shared schemas.|
|Genie Space returns wrong answers|Pre-warm with 6+ questions. Add detailed instructions. Test edge cases.|
|Agent produces incorrect synthetic data distributions|QA agent validates distributions with SQL queries at Sprint 1 exit.|
|Agent-built dashboard has poor visual hierarchy|Human reviews dashboard layout at Sprint 2 exit before proceeding.|

## Sprint Summary

|   |   |   |
|---|---|---|
|Sprint|Parallelizable|Deliverables|
|0. Environment Validation|Yes (all checks parallel)|Capability checklist, fallback map|
|1. Data Foundation|Yes (data gen + serving)|Tables, synthetic data, AI Gateway endpoints|
|2. Analytics|Yes (dashboard + Genie + MLflow)|Dashboard, Genie Space, MLflow experiment|
|3. Interactive|Yes (app + guardrails + governance)|Routing app, guardrails demo, governance query|
|4. Integration|Partially (wiring then soak test)|Cross-demo wiring, landing page, soak test|
|5. Hardening|Partially (reliability then rehearsal)|Reset notebook, backup slides, cheat sheet, practice runs|