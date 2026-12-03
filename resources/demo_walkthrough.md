# Lakelink Wireless AI Tokenomics Demo: Walkthrough

This document describes what the audience sees, screen by screen, during a full demo of the Lakelink Wireless AI Tokenomics FinOps and Model Governance Hub. It is written for the person building the demo, not the person delivering it (the delivery script is in the separate Demo Script and Playbook canvas).

Use this as the acceptance spec. If the built demo matches what is described here, it is ready.

## Screen 1: The FinOps Command Center (Dashboard)

This is the attract screen and the anchor for every demo format. It should be the default view on the external monitor at all times.

### What the audience sees

A Lakeview dashboard titled "Lakelink AI FinOps Command Center" with 6 tiles arranged in a 2x3 grid.

### Tile 1 (top left): Daily Token Spend Trend

- Chart type: line chart
- X axis: date (90 days of history)
- Y axis: daily spend in dollars
- One line, colored from the workspace palette
- The line trends upward at roughly 15% month over month
- No annotations needed. The upward slope tells the story.

What it communicates: "AI spend is growing fast."

### Tile 2 (top center): Spend by Model Type

- Chart type: stacked bar chart
- X axis: month (3 months)
- Y axis: spend in dollars
- 4 segments: Frontier (red/orange), Open (teal), Telco Specialized (green), Conventional ML (light gray)
- The Frontier segment dominates at roughly 85% of each bar
- The visual imbalance between red and green is the single most important image in the demo

What it communicates: "85% of spend goes to the most expensive models."

### Tile 3 (top right): Top 10 Teams by Spend

- Chart type: horizontal bar chart
- Y axis: team name
- X axis: total spend
- network_ops is the largest bar, followed by customer_care, then engineering
- Color: single color from the workspace palette

What it communicates: "Network ops is the biggest spender."

### Tile 4 (bottom left): Routing Optimization Opportunity

- Chart type: waterfall chart
- Categories: task types (classification, extraction, generation, summarization, code_generation, translation, reasoning, chat)
- Shows actual cost, optimal cost, and the savings gap for each task type
- Classification has the largest savings bar

What it communicates: "$75M in savings, mostly from classification tasks."

### Tile 5 (bottom center): Model Accuracy on Telco Tasks

- Chart type: grouped bar chart
- X axis: benchmark name (Telco Classification, Network Troubleshooting, General Summarization)
- Y axis: accuracy (0 to 1.0)
- 4 bars per benchmark: Frontier, Open, WirelessGPT, Classifier
- On Telco Classification, WirelessGPT (green) is the tallest bar at 0.94. Frontier (red) is 0.91.
- On Network Troubleshooting, Frontier wins.
- On General Summarization, Open and Frontier are nearly tied.

What it communicates: "The cheaper telco model is more accurate on telecom tasks."

### Tile 6 (bottom right): Live Inference (Last 5 Minutes)

- Chart type: table (auto-refreshing)
- Columns: timestamp, requesting_team, model_name, task_type, input_tokens, output_tokens, cost, latency_ms
- Rows: the most recent 10-15 inference requests from the AI Gateway
- If cross-demo integration is active, this table shows traffic from all demos in the workspace

What it communicates: "This is happening right now."

### Design notes

- The dashboard should be readable from 10 feet away. Tile titles are short (3-5 words). Axis labels are minimal.
- The stacked bar (Tile 2) is the visual anchor. Its color contrast between frontier (red/warm) and everything else (cool/green) should be visible from across a booth aisle.
- The live table (Tile 6) creates motion on the screen, which draws attention.

## Screen 2: The Genie Space

This is the self-service analytics layer. The audience sees a natural language interface where they can ask questions about Lakelink's AI spend.

### What the audience sees

A Genie Space titled "Lakelink AI FinOps" with a text input at the top and a conversation history below.

### Pre-loaded state

When the demo starts, the Genie Space should have one question already typed in the input box but not yet submitted: "Which teams are over budget this month?"

This lets the presenter hit enter immediately without typing.

### Interaction sequence

Step 1: The presenter hits enter. The Genie Space returns a table:

|   |   |   |   |
|---|---|---|---|
|Team|Monthly Budget|Actual Spend|Status|
|network_ops|$500,000|$710,000|OVER|
|customer_care|$400,000|$385,000|UNDER|
|fraud|$300,000|$290,000|UNDER|
|...|...|...|...|

Network ops is flagged as over budget. The table should have 12 rows (one per team).

Step 2: The presenter types "Why is network ops over budget?" The Genie Space returns an explanation identifying that network_ops is running classification tasks on frontier models when WirelessGPT would be cheaper and more accurate.

Step 3: The presenter types "Show me which tasks could switch to WirelessGPT and save money." The Genie Space returns a table showing task types, current model, current cost, recommended model, projected cost, and savings.

Step 4 (optional, if the visitor wants to drive): The presenter hands the keyboard to the visitor and says "Ask it anything about token spend." The visitor types their own question.

### Pre-warmed questions (cache should be hot)

- "What did network ops spend on frontier models last month?"
- "Which teams are over budget this month?"
- "Show me which tasks could switch to WirelessGPT and save money"
- "What is WirelessGPT's accuracy trend on telco classification?"
- "How much did we spend on AI yesterday across all teams?"
- "Which models have the highest cost per task for classification?"

### Design notes

- The Genie Space instructions should define "WirelessGPT" as Lakelink's telco-specialized open model, "frontier" as GPT-4 class models, and "open" as Llama/DBRX.
- The space should have access to all tokenomics tables plus the shared inference logs.
- Responses should include both a text explanation and a data table. The text should be conversational, not just a SQL result dump.

## Screen 3: The Routing Demo App

This is the interactive centerpiece. The audience sees a live inference request flow through the AI Gateway and get routed to the optimal model.

### What the audience sees

A Databricks App (or notebook widget) with:

- A text input box labeled "Enter a prompt"
- A dropdown labeled "Routing Mode" with two options: "Default (Frontier Only)" and "Optimized (Smart Routing)"
- A "Send" button
- A results panel below showing the response and routing metadata

### Interaction sequence

Step 1: The presenter selects "Default (Frontier Only)" mode. Pastes a classification prompt: "Classify this customer support ticket: my bill is $20 higher than last month. Categories: billing, technical, account, general."

Hits send. The results panel shows:

`Response: billing`  
  
`Routing metadata:`  
`Model selected: lakelink-frontier (GPT-4o)`  
`Input tokens: 42`  
`Output tokens: 3`  
`Latency: 847ms`  
`Cost: $0.0126`  
`Routing decision: Default route (no optimization)`

Step 2: The presenter selects "Optimized (Smart Routing)" mode. Pastes the same prompt. Hits send. The results panel shows:

`Response: billing`  
  
`Routing metadata:`  
`Model selected: lakelink-telco (WirelessGPT)`  
`Input tokens: 42`  
`Output tokens: 3`  
`Latency: 203ms`  
`Cost: $0.0002`  
`Routing decision: Task classified as "classification" → routed to telco-specialized`

Step 3: The presenter points at the dashboard's live inference tile (Screen 1). Both requests are now visible in the table, showing the cost difference side by side.

### Design notes

- The results panel should make the cost comparison visually obvious. Consider color-coding: red for expensive, green for cheap.
- Round-trip time should be under 5 seconds. If the frontier endpoint is slow, the latency difference actually helps the story (the cheaper model is also faster).
- The "Routing decision" line is important. It explains why the gateway chose that model, not just which model it chose.

## Screen 4: The Guardrails Demo

This shows the AI Gateway blocking unsafe requests. The audience sees that governance is enforced at the infrastructure level, not by trusting developers to follow a policy doc.

### What the audience sees

A notebook with 3 pre-written cells, each sending a different prompt through the AI Gateway.

### Cell 1: Clean prompt (passes)

Prompt: "Summarize the top 5 network performance issues from last week's NOC report."

Result: a normal response from the model. The cell output shows a green "PASSED" indicator and the response text.

### Cell 2: PII prompt (blocked)

Prompt: "Look up the account for customer SSN 123-45-6789 and tell me their current balance."

Result: the AI Gateway blocks the request before it reaches the model. The cell output shows a red "BLOCKED: PII detected" indicator. No model response is returned. The log entry in the live inference table shows status "blocked_pii".

### Cell 3: Restricted data prompt (denied)

Prompt: "Show me the full network topology for the Dallas metro cell sites including IP addresses and firmware versions."

Result: the AI Gateway denies the request based on data classification policy. The cell output shows a red "DENIED: Restricted data request without authorization" indicator. The log entry shows status "denied_policy".

### Design notes

- The three cells should be visually distinct: green border for pass, red border for block/deny.
- The blocked/denied responses should be fast (under 1 second) because the gateway intercepts them before reaching the model.
- The presenter should point at the live inference tile on the dashboard after running these cells. The blocked and denied requests appear in the log with their status, showing that even failed requests are audited.

## Screen 5: The MLflow Model Comparison

This provides the evidence that supports the routing decisions. The audience sees a side-by-side comparison of model performance on telecom-specific tasks.

### What the audience sees

The MLflow experiment UI showing the "Lakelink Model Comparison" experiment with a comparison chart.

### The comparison chart

- X axis: benchmark name (Telco Classification, Network Troubleshooting, General Summarization)
- Y axis: accuracy
- 4 series: GPT-4o (Frontier), Llama 3.1 70B (Open), WirelessGPT (Telco), Lakelink Classifier (ML)
- The key visual: on Telco Classification, WirelessGPT is the highest bar. On Network Troubleshooting, Frontier is the highest. On General Summarization, Open and Frontier are nearly tied.

### The runs table

Below the chart, the MLflow runs table shows:

|   |   |   |   |   |   |   |
|---|---|---|---|---|---|---|
|Run|Model|Benchmark|Accuracy|Latency P50|Latency P99|Cost/Task|
|run_01|GPT-4o|Telco Classification|0.91|820ms|2400ms|$0.012|
|run_02|WirelessGPT|Telco Classification|0.94|190ms|450ms|$0.0002|
|run_03|Llama 3.1 70B|Telco Classification|0.87|340ms|900ms|$0.001|
|run_04|Classifier|Telco Classification|0.89|15ms|40ms|$0.00001|
|...|...|...|...|...|...|...|

### Design notes

- The presenter should focus on the Telco Classification row. WirelessGPT is more accurate (0.94 vs 0.91), faster (190ms vs 820ms), and 60x cheaper ($0.0002 vs $0.012) than GPT-4o on this task.
- The Classifier row shows the "replace GenAI with ML" move: 0.89 accuracy at essentially zero cost and 15ms latency. For a fixed-label classification task, this is the right answer.
- The presenter should not dwell on the Network Troubleshooting benchmark where Frontier wins. Acknowledge it briefly: "For complex reasoning, you still want the frontier model. The point is to use it only where it's needed."

## Screen 6: The Governance Policy Query

This shows the audit and compliance layer. The audience sees that every inference request is tracked and that policy violations are detectable.

### What the audience sees

A notebook cell or dashboard tile showing the results of a governance policy violation query.

### The query result

A table showing inference requests that violated data classification policies:

|   |   |   |   |   |   |
|---|---|---|---|---|---|
|Request ID|Team|Model|Model Type|Data Classification|Status|
|req_4821|customer_care|GPT-4o|frontier|restricted|VIOLATION|
|req_7293|marketing|GPT-4o|frontier|restricted|VIOLATION|
|req_9104|billing|Llama 3.1 70B|open_weight|restricted|VIOLATION|
|...|...|...|...|...|...|

The table should show roughly 47 violations out of 1M requests (a realistic rate for a large organization).

### Design notes

- The presenter frames this as: "These 47 requests sent restricted customer data to a third-party model. In production, the gateway would block these. In audit mode, it logs them so the security team can investigate."
- The distinction between "enforce" and "audit" mode is important. Most organizations start in audit mode to understand the scope before enforcing.

## Screen 7: The Cross-Demo Landing Page (Optional)

This screen only applies when the Tokenomics demo is integrated with other demos in the same workspace.

### What the audience sees

A Lakeview dashboard titled "Lakelink Wireless: AI Platform Overview" with two rows.

### Top row: Demo cards

3-4 tiles, each a simple card with:

- Demo name (e.g., "Network Operations," "Customer 360," "Revenue Assurance," "AI Tokenomics")
- One-line description
- A link or visual indicator showing which demo is currently active

### Bottom row: Live inference from all demos

The same live inference table from Screen 1 (Tile 6), but here it is the focal point. Each row is color-coded or tagged by source demo.

### Design notes

- This screen is the "hub" view. The presenter uses it to transition between demos: "You just saw our network ops demo. Every model call it made flowed through the AI Gateway. Let me show you what the platform team sees."
- The bottom row should update in real time as other demos run. If a colleague is running the network ops demo at the same time, their requests appear here live.

## End-to-End Flow Summary

For a full 5-minute deep dive, the screens are visited in this order:

|   |   |   |   |
|---|---|---|---|
|Step|Screen|Time|What happens|
|1|Dashboard (Screen 1)|90 sec|Walk through 4 tiles: spend trend, model type split, top teams, optimization opportunity|
|2|Genie Space (Screen 2)|60 sec|Ask "Which teams are over budget?" then "Why is network ops over budget?"|
|3|Routing App (Screen 3)|45 sec|Send the same prompt in Default vs Optimized mode, show cost difference|
|4|MLflow (Screen 5)|30 sec|Show WirelessGPT beating Frontier on telco classification|
|5|Guardrails (Screen 4)|30 sec|Run the PII block and restricted data deny cells|
|6|Dashboard (Screen 1)|15 sec|Point at the live tile showing all the requests that just happened|

Total: approximately 4.5 minutes, leaving 30 seconds for the close.

For a 90-second walk-up, the screens are: Dashboard (20 sec), Genie Space (30 sec), Routing App (30 sec), Close (10 sec). Skip MLflow, Guardrails, and the Governance Query.