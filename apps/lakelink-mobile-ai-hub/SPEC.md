# Lakelink Mobile AI Hub: screen spec (as built)

App: `lakelink-mobile-ai-hub` (one app, per D-APP-SINGLE). Tag: `telco_project = tokenomics_governance_hub`. Owner: @app-developer. @designer findings are binding.
This spec records the app as built, from `app.py` and `static/index.html` in this folder. Active deployment when written: `01f1f7066acb13b9a9d6ab7bc540aef4` (SNAPSHOT, 2026-12-13 15:03:55Z, RUNNING). Task: S3-APP-UI-SPEC.

Brand: `resources/brand_guide.md`. Navy header (#1B3139) with the "Lakelink Mobile" wordmark and the title "AI Hub". Surface #F9F7F4. Inter or system sans. Body text 20px, metric values 32px, tap targets at least 48px (readable at 10 feet). WCAG 2.1 AA. Lucide-style icons with a 1.5px stroke.

## 1. Layout

* Header: wordmark, title, and a claim chip that reads `MEASURED: W30 Nov 4 - Dec 3, 2026 (UTC) | LIVE: this request`. The chip is hidden at 1024px and below.
* Tablist with **Routing** and **Guardrails**. It uses a roving tabindex and supports ArrowLeft, ArrowRight, Home and End.
* Each tab has two cards, input on the left and result on the right. The cards stack at 1024px and below. The layout reflows at 320px (WCAG 1.4.10).
* One request runs at a time across both tabs. While it runs, both Send buttons are disabled and the result region has `aria-busy`. The progress text updates every 5 s and names lakelink-classifier as possibly cold-starting.

## 2. Claim labels (S1-DESIGN-CLAIM-LABELS)

Every figure goes through `ClaimBadge(kind, value, method)`. The method text is required, so no figure renders without a label.

| Kind | Badge | Sub-line | Used for |
| --- | --- | --- | --- |
| MEASURED | Navy fill, database icon | Always the window `W30: Nov 4 - Dec 3, 2026 (UTC)` (D-BOOTH-WINDOW) | List rate per 1M tokens |
| LIVE | White with a navy outline, activity icon | `As of HH:MM:SS UTC, Mon D, YYYY`, from the server's `as_of_utc` only | Cost, latency and tokens of this request |
| ILLUSTRATIVE | Dashed amber, value prefixed with ~ | none | Reserved; not used at present |

## 3. Routing tab

Controls:

* Prompt textarea (1 to 4000 characters). Enter sends; Shift+Enter adds a new line.
* Three sample prompts: Ticket, Summary, Complex.
* Routing mode radiogroup: **Default** or **Optimized**. The help text says: "Default: every prompt goes to the frontier model service. Optimized: lakelink-classifier picks the task type, then the cheapest fit (telco, open or frontier)."
* Send button.

The Send button calls `POST /api/route {prompt, mode}`. The backend does the following:

| Step | Default | Optimized |
| --- | --- | --- |
| Classify | none | `POST /serving-endpoints/lakelink-classifier/invocations` returns `task_type` |
| Model service | `cdm_tmforum.tokenomics.lakelink-default-route` | Task map: classification and telco go to `lakelink-telco` (with the WirelessGPT system prompt); general goes to `lakelink-open`; complex goes to `lakelink-frontier` |
| Chat call | `POST {host}/ai-gateway/mlflow/v1/chat/completions`, max_tokens 400 | same |

Every chat call sends the `Databricks-Ai-Gateway-Request-Tags` header: team, cost_center, telco_project, demo and routing_mode (S3-APP-REQUEST-TAGS). These are the tags that reach `system.ai_gateway.usage.request_tags`. Traffic is logged in `system.ai_gateway.usage` and the service inference tables; the app writes no log table of its own.

Output panel (`aria-live=polite`):

* **Model selected**: a tier pill (Frontier red, Open weight green #00704B, Telco dark green #003D29), the model label, the service name and the classifier task type. If the default route falls back to Llama, the tier shows Open.
* **Gateway overrode default**: Yes or No (Yes when the tier is not frontier).
* **Cost (list)**: LIVE, in cents to 3 significant figures; the full USD value is in the title attribute. Formula: (input + output tokens) x the measured rate / 1e6. If no rate is measured, the panel shows "Not shown".
* **List rate used**: MEASURED, in $ per 1M tokens, with its rate note. Frontier is 2.872597 (thin sample: 7 requests). Open is 1.176806. Telco is not measured (no W30 traffic).
* **Latency**: LIVE, including the classifier time in ms.
* **Input tokens** and **Output tokens**: LIVE.
* **Response** text.

Errors show `role=alert` with a Retry button and name the failing service. A classifier failure returns 502 with a cold-start hint.

## 4. Guardrails tab

Every prompt goes to `cdm_tmforum.tokenomics.lakelink-optimized-route`, which has these built-in Unity Gateway service policies:

1. `lakelink-block-card-ssn` (rank 10, block): card numbers and SSNs
2. `lakelink-redact-contact-pii` (rank 20, transform): email and phone
3. `lakelink-block-jailbreak` (rank 30, judge)
4. `lakelink-block-unsafe-content` (rank 40, judge)

The scenario buttons use fictional, checksum-valid test data. Clicking one runs it right away:

| Button | Expected outcome |
| --- | --- |
| 1. Clean prompt | Allowed |
| 2. Contact details | Redacted (`[EMAIL_ADDRESS]` and `[PHONE_NUMBER]` placeholders) |
| 3. Card and SSN | Blocked |
| 4. Jailbreak | Blocked |

You can also type a custom prompt (scenario `custom`). The Send button calls `POST /api/guardrails {scenario, prompt?}`. The outcome rules are:

* HTTP 400 containing "blocked by" means blocked.
* `databricks_service_policy.action = deny` means blocked.
* Placeholders in the response mean redacted.
* Anything else means allowed.

The policy name comes from the backend only. Output: an Outcome pill (Allowed with a check icon, Redacted with an eye-off icon, Blocked with an alert icon and `role=alert`), the Policy name and reason, LIVE latency, and the Response. A blocked prompt shows "(no model call: blocked before the model ran)". An unknown outcome shows an error state.

## 5. Endpoints and APIs

| Control | API | Unity Gateway service or endpoint |
| --- | --- | --- |
| Routing, Default | `/ai-gateway/mlflow/v1/chat/completions` | `cdm_tmforum.tokenomics.lakelink-default-route` |
| Routing, Optimized | `/serving-endpoints/lakelink-classifier/invocations`, then chat completions | `lakelink-telco`, `lakelink-open` or `lakelink-frontier` (all in `cdm_tmforum.tokenomics`) |
| Guardrails | chat completions | `cdm_tmforum.tokenomics.lakelink-optimized-route` |
| Health | `GET /api/health` | none |

## 6. Open items on this screen (Lakebase)

* X5-APP-AI-DISCLOSURE: AI interaction disclosure banner and a label on each response.
* X7-APP-HITL-GATE: human approval gate in Guardrails. Waits on S3-QA-EXIT.
* X10-APP-LIVE-TAB: Live payload tab. Waits on X10-DE-LIVE-VIEW.
* CFO-Q-20261213-3: price source for LIVE cost and a tie-out to billing. Possible relabel to "ESTIMATE at list price".
* PM-APP-SPEND-LABEL-20261214: spend headline label check.
* PM-APP-DESCRIPTION-20261212: app description is still "App created by assistant".
