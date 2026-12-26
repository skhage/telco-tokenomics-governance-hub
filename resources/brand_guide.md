# Lakelink Mobile Brand and Booth-Readability Guide

Owner: @designer. Status: BINDING for every dashboard, Genie space, app and notebook output in the Lakelink Mobile AI Tokenomics and Model Governance Hub (task S0-DESIGN-BRAND, 2026-12-03).
Applies to: S2-DASHBOARD ("Lakelink Mobile AI FinOps Command Center"), S3-ROUTING-APP, S3 guardrails cells, S4 landing page, S5 backup slides. @designer reviews against this file in S2-DESIGN-DASH and S3-DESIGN-APP; any deviation is a binding remediation.

## 1. Name and voice

* Company name is **Lakelink Mobile** everywhere: titles, tile headers, Genie instructions, app header, alt text, slide footers. The project plan says "Lakelink Wireless"; never ship that string. Never use real company names.
* Plan titles are rewritten: "Lakelink Mobile AI FinOps Command Center" (dashboard), "Lakelink Mobile AI FinOps" (Genie space), "Lakelink Mobile Model Comparison" (MLflow).
* WirelessGPT is the product name of Lakelink Mobile's telco model; keep it as one word.
* Never call an assistant "copilot". Use "assistant" or "agent".
* Voice: short, declarative, number-first ("72.5% of tokens go to frontier"), no exclamation marks, no emoji.
* Every scale, cost or savings number carries a MEASURED or ILLUSTRATIVE label (section 6, D-SCALE-CLAIMS). Dropped claims never ship: "600+ models", "85% frontier skew", fixed "~$75M savings".

## 2. Color palette

All ratios below were computed with the WCAG 2.1 relative-luminance formula. Default canvas is light (Lakeview default theme).

### Core brand

| Token | Hex | Use | Contrast on white | Contrast on surface #F9F7F4 |
| --- | --- | --- | --- | --- |
| brand-red | #FF3621 | Frontier tier, alerts, primary accent shapes (not body text) | 3.62 | 3.39 |
| brand-red-text | #C4210F | Red text or numbers (e.g. overspend values) | 5.88 | 5.50 |
| navy | #1B3139 | Headings, KPI numbers, header bar | 13.59 | 12.71 |
| ink | #11171A | Body text, data labels on light fills | 18.08 | 16.91 |
| slate-text | #4A5D68 | Secondary text, captions, axis ticks | 6.87 | 6.42 |
| slate | #6E8898 | Gridlines and non-data shapes only (never text below 24px) | 3.72 | 3.48 |
| surface | #F9F7F4 | Page and card background | - | - |
| white | #FFFFFF | Tile background, segment separators | - | 1.07 |

### Model-tier palette (binding; same order everywhere)

The plan's story is red frontier vs green open/telco/ML. Brand green #00A972 is NOT allowed next to brand-red: the pair is only 1.19:1 in luminance (1.09:1 under deuteranopia), so the frontier vs non-frontier split disappears across an aisle and for color-blind visitors. Use the dark-green ramp below.

| Tier | Hex | Contrast on white | Label color on fill | Notes |
| --- | --- | --- | --- | --- |
| Frontier | #FF3621 | 3.62 | ink #11171A (5.00) | Always the bottom segment / first bar |
| Open weight | #00704B | 6.14 | white (6.14) | |
| Telco (WirelessGPT) | #003D29 | 12.36 | white (12.36) | Hero color for "WirelessGPT wins"; 3.41:1 vs frontier, 4.30:1 under deuteranopia |
| Conventional ML | #339966 | 3.57 | ink #11171A | |
| Other / unknown | #6E8898 | 3.72 | ink | Shown separately, never merged into a tier |

Rules:
* Tier colors are fixed by tier, never by series order. Frontier is always #FF3621 on every chart, table highlight and app badge.
* Stacked or adjacent fills must be separated by a 2px white gap (stroke). Every tier color is at least 3:1 against white, so this meets WCAG 1.4.11 (non-text contrast) even where two greens or red and green touch.
* Color is never the only cue (WCAG 1.4.1): direct-label segments with tier name and percent ("Frontier 72.5%"), or use a legend placed in the same order as the stack.
* Do not use #00A972 or #FF8C69 for data on light canvas (2.84 and 2.13 on surface). #00A972 is allowed only as a large decorative accent or on the navy dark canvas.

### Secondary data-viz sequence (non-tier charts, e.g. teams)

Use single-hue emphasis: highlight the one bar the story is about in brand-red (#FF3621) or telco (#003D29), all other bars slate #6E8898. Do not rainbow-color 12 teams.

### Dark canvas (attract-loop screen only, optional)

Background navy #1B3139. Text #F9F7F4 (12.71). Muted text #9FB3BF (6.26). Frontier #FF3621 (3.76), Open #00A972 (4.48), Telco #7FD4B4 (7.75), ML #B8E6D3 (9.90). Same 2px separator rule using navy as the gap color.

## 3. Booth readability at 10 feet

Viewing assumption: 55-65 inch 1080p or 4K display, 10 ft (3 m) from the visitor, dashboard at 100% zoom, full screen.

### Type scale (minimum rendered size at 1080p)

| Element | Minimum | Weight | Color |
| --- | --- | --- | --- |
| Dashboard / app title | 40px | Bold | navy |
| Tile title | 28px | Semibold | navy |
| KPI counter value | 72px | Bold | navy or brand-red-text |
| KPI caption | 24px | Regular | slate-text |
| Data labels, axis ticks, legend | 20px | Regular / semibold | ink or slate-text |
| Table body (live inference tile) | 20px | Regular | ink |
| Footnotes / source line | 16px (not needed at 10 ft) | Regular | slate-text |

Font: Inter, falling back to the system sans-serif. No condensed, light (300) or italic body text.

### Layout

* 6 tiles max per screen (plan's 2A grid: 3 columns x 2 rows on the 6-column Lakeview grid). No scroll on the booth screen; anything below the fold moves to a second page.
* One message per tile. Tile title states the takeaway, not the metric name: "Frontier: 9% of requests, 73% of tokens", not "Spend by model type". Use measured values only (D-SCALE-CLAIMS); never the plan's 85% figure.
* Axis labels: at most 3 words (plan rule). No rotated axis labels. Abbreviate currency ($M, $K) and tokens (B, M).
* Max 5 categories per chart before grouping into "Other"; Top-10 teams chart is a horizontal bar with direct value labels, no x-axis.
* No gridlines except a light slate horizontal baseline; no 3D, no pie/donut for the frontier vs non-frontier split (use the stacked bar the plan specifies, with measured request and token shares per D-SCALE-CLAIMS).
* 8px spacing grid; 24px minimum padding inside tiles.
* Lines: 4px minimum stroke for trend lines; markers off except the last point, which is labeled.
* Waterfall (routing optimization): increases in brand-red, decreases (savings) in telco #003D29, total in navy; label the total in 28px+.
* Live inference table: max 8 visible rows, 4-5 columns (time, demo, model, tokens, cost), frontier rows flagged with a red tier badge plus the word "Frontier".
* Every dashboard embeds its Genie agent (CEO directive); the Genie entry point must be visible without scrolling.

## 4. WCAG 2.1 AA checklist

* 1.4.3 Text contrast: 4.5:1 for text under 24px (18.66px bold); 3:1 for larger text. Use the hex values in section 2; do not tint them.
* 1.4.11 Non-text contrast: 3:1 for chart marks, focus rings, input borders, and icons against adjacent colors.
* 1.4.1 Use of color: tier must be readable from labels or position, not color alone.
* 1.4.4 / 1.4.10 Resize and reflow (apps): usable at 200% zoom and at 320px width without horizontal scroll.
* 2.1.1 Keyboard (apps): prompt box, routing-mode select and Send button reachable and operable by keyboard; Enter submits.
* 2.4.7 Focus visible: 3px navy (#1B3139) focus ring with 2px offset on light canvas.
* 4.1.3 Status messages: routing result, latency and guardrail block messages announced via aria-live="polite"; blocks use role="alert".
* 1.1.1 Text alternatives: every chart image in the backup deck has alt text stating the takeaway.

## 5. App rules (S3 routing app, guardrails demo)

* Single-screen layout: header bar (navy, white "Lakelink Mobile" wordmark, 28px), prompt panel left, result panel right; stacks vertically under 1024px.
* Controls: 48px minimum height, 16px+ input text (20px at booth), visible labels (not placeholder-only).
* Routing mode is a two-option segmented control labeled "Default" and "Optimized".
* Result panel order: model selected (tier badge with tier color + tier name), gateway override (Yes/No as text plus icon), cost, latency, input/output tokens, then response text. Numbers in 28px+.
* Guardrail outcomes: Blocked = brand-red-text #C4210F text with an alert icon and the word "Blocked"; Redacted = navy text with the word "Redacted"; Allowed = telco #003D29 with the word "Allowed". Never a color chip alone.
* Icons: Lucide, 1.5px stroke, 24px minimum.
* Loading state within 200ms of Send; error state names the endpoint and offers Retry.
* Tag the app telco_project = tokenomics_governance_hub; log it in asset_ledger.

## 6. Claim labels: MEASURED vs ILLUSTRATIVE (task S1-DESIGN-CLAIM-LABELS, decision D-SCALE-CLAIMS)

Binding for @data-analyst (dashboards, Genie), @app-developer (lakelink-mobile-ai-hub), @devops (landing page) and @designer (S5 backup slides). Added 2026-12-04.

### 6.1 Which label

| Label | Use for | Required method text |
| --- | --- | --- |
| MEASURED | Any figure computed from real Unity Gateway telemetry (`system.ai_gateway.usage`, inference tables, trace table) or `system.billing.list_prices` for this workspace or account | Source + scope + the W30 window string (section 6.6), e.g. "Unity Gateway usage, this workspace. W30: Nov 4 - Dec 3, 2026 (UTC)" |
| MEASURED, annualized | A measured 30-day figure scaled to a year | "W30 measured x 365/30" shown next to the number, plus the W30 window string |
| ILLUSTRATIVE | Any customer-scale extrapolation (measured per-request waste ratio x a stated volume input such as the 40B tokens/day what-if slider) | Exact phrase "Illustrative customer-scale extrapolation" + the formula and the input value, e.g. "measured waste ratio x 40B tokens/day input" |

Rules:
* Every number on a booth surface has exactly one label. A tile with no number (e.g. a policy table) needs none.
* A single tile never mixes MEASURED and ILLUSTRATIVE values. Split it into two tiles or two panels.
* ILLUSTRATIVE values are never presented as Lakelink Mobile actuals: no "Lakelink Mobile saves", use "At 40B tokens/day, a customer could save".
* Scope words are fixed: "this workspace" or "account-wide" for MEASURED; never "Lakelink Mobile" as the owner of a measured number unless the workspace is the demo tenant.

### 6.2 Visual style (light canvas)

The two labels differ in four cues at once (WCAG 1.4.1: color is never the only cue): word, shape, border style and icon.

| Element | MEASURED | ILLUSTRATIVE |
| --- | --- | --- |
| Badge text | `MEASURED` (uppercase, semibold, 0.04em tracking) | `ILLUSTRATIVE` (uppercase, semibold, 0.04em tracking) |
| Badge shape | Solid pill, navy #1B3139 fill, white text (13.59:1) | Outline pill, 2px dashed border amber #8A4B00 on tint #FFF4E0, amber #8A4B00 text (6.24:1 on tint, 6.80:1 border vs white) |
| Icon (Lucide 1.5px, 24px) | `database` | `sliders-horizontal` |
| Badge size | 20px text, 32px pill height, 12px horizontal padding | same |
| Number color | navy #1B3139 or brand-red-text #C4210F (unchanged) | slate-text #4A5D68 (6.87:1), prefixed with "~" (e.g. "~$4.1M/yr") |
| Method line | 20px slate-text under the number: source + window | 20px slate-text under the number: "Illustrative customer-scale extrapolation" + formula + input value |
| Placement | Top-left of the tile, directly under the tile title | Top-left of the tile, directly under the tile title; plus a full-width banner (below) when the whole page is illustrative |

Amber #8A4B00 is a label color only. Never use it for data marks (1.88:1 vs frontier red).

LIVE badge (ruling 2026-12-08, S3-DESIGN-GUARDRAILS-TAB, approved as built in lakelink-mobile-ai-hub): outline pill, white #FFFFFF fill, 2px solid navy #1B3139 border, navy text (13.59:1), uppercase `LIVE`, Lucide `activity` icon, same 20px / 32px size as MEASURED. It differs from MEASURED in fill (outline vs solid), icon (activity vs database) and word, and from ILLUSTRATIVE in border style (solid vs dashed) and color. Use it for per-call figures only (latency, cost, tokens of this request). Never pair it with the W30 string.

Illustrative page banner: full-width bar, tint #FFF4E0, 2px dashed amber #8A4B00 bottom border, 24px ink #11171A text (16.59:1): "Illustrative customer-scale extrapolation. Inputs are what-if values, not Lakelink Mobile actuals."

### 6.3 Dark canvas (attract loop)

* MEASURED: solid pill #F9F7F4 fill, navy text (12.71:1).
* ILLUSTRATIVE: outline pill, 2px dashed #FFC870 border, #FFC870 text on navy (8.90:1).
* Illustrative numbers in muted #9FB3BF (6.26:1) with "~" prefix.

### 6.4 Implementation by surface

* Lakeview dashboard (@data-analyst): custom badges are not available, so put the label as the first word of the widget description (subtitle): "MEASURED: Unity Gateway usage, this workspace. W30: Nov 4 - Dec 3, 2026 (UTC)" or "ILLUSTRATIVE: customer-scale extrapolation, measured ratio x 40B tokens/day". Illustrative tiles go on a separate page named "What-if (illustrative)" with a markdown text widget at the top carrying the banner sentence as an H3. Counter values for ILLUSTRATIVE use the "~" prefix in the formatted value.
* Genie space (@data-analyst): instructions must tell Genie to start any extrapolated answer with "Illustrative customer-scale extrapolation:" and to state the source table and window for measured answers.
* App lakelink-mobile-ai-hub (@app-developer): implement one `ClaimBadge` component with `kind="measured"|"illustrative"` and a required `method` prop (no default, so a figure cannot render unlabeled). The 40B tokens/day slider has the visible label "What-if volume (tokens/day)" and sits inside the ILLUSTRATIVE panel. Badge text is real text (not an image) so screen readers read "Measured" or "Illustrative" before the value; set `aria-describedby` from the number to the method line.
* Backup slides (@designer, S5): same badges in the slide corner; alt text starts with the label word.

### 6.5 Review checks (@designer, @qa)

* Every visible number has a label and a method line.
* No ILLUSTRATIVE value in navy or red, and none without "~".
* No dropped claim string ("600+", "85%", "$75M", "Lakelink Wireless") on any surface.
* Labels readable at 25% screenshot scale and under deuteranopia simulation.
* Every aggregate MEASURED number shows the exact W30 string "W30: Nov 4 - Dec 3, 2026 (UTC)" (section 6.6), visible without hover, unwrapped, at 20px or larger.
* No rolling-window wording on any booth surface: "last 30d", "last 30 days", "30d to", "rolling", "past month" (D-BOOTH-WINDOW).
* No W30 string on live figures (live tile, live app call); those say "Live".

### 6.6 W30 window footnote (task S1-DESIGN-WINDOW-FOOTNOTE, decision D-BOOTH-WINDOW)

Added 2026-12-06. Binding for @data-analyst (S2-DASHBOARD, S4-LANDING, Genie), @app-developer (lakelink-mobile-ai-hub), @devops (S4-WIRE-DEMOS surfaces) and @designer (S5-BACKUP-SLIDES).

**Canonical string** (copy exactly; no other date format): `W30: Nov 4 - Dec 3, 2026 (UTC)`

* W30 = [2026-11-04 00:00, 2026-12-04 00:00) UTC. The end date shown is Dec 3 because the window is closed at midnight Dec 4.
* Keep the string on one line: in apps use `white-space: nowrap` on the window span; in Lakeview/slides never break it across lines.
* Narrow-width exception (amended 2026-12-11, S3-DESIGN-APP; widened 2026-12-21, DES-APP-REFLOW-NAV-WINDOW-20261214): below 1440px viewport width the app lets the window span wrap (`white-space: normal`), so WCAG 1.4.10 reflow passes at 320px and the as-of and W30 lines do not overlap the next metric at 1280/1366px laptop widths. The 1920x1080 booth screen (1440px and wider) keeps nowrap.
* If D-BOOTH-WINDOW moves, @pm changes the string in the decision and every surface updates in the same change. Do not hard-code it in more than one place per surface (app: one `WINDOW_LABEL` constant; dashboard: one text widget + descriptions).

**Which numbers carry it**

| Figure type | Window text |
| --- | --- |
| Aggregate MEASURED (requests, tokens, error rate, spend, shares, tokens/request, savings on real traffic) | `W30: Nov 4 - Dec 3, 2026 (UTC)` |
| MEASURED, annualized | `W30 measured x 365/30` + the W30 string |
| ILLUSTRATIVE | The W30 string only inside the formula when the measured ratio comes from W30: "measured W30 waste ratio x 40B tokens/day input". Never on the badge itself. |
| Live (live inference tile, live routing/guardrail call latency, cost per call) | `Live` or `Live, last 60 min` (amended 2026-12-17, DA-DES-LIVE-WINDOW-20261217: a 5-min window was empty 73% of minutes). Never W30. |

**Placement and size by surface (10-foot readability, 1080p)**

| Surface | Placement | Size / color | Contrast |
| --- | --- | --- | --- |
| Lakeview tile | Widget description (subtitle): `MEASURED: <source>, this workspace. W30: Nov 4 - Dec 3, 2026 (UTC)` | Lakeview subtitle size (not adjustable), so the page strip below is the 10-ft carrier | default theme |
| Lakeview page strip | Full-width markdown text widget, row 1 directly under the page title, 1 grid row tall: H3 `All MEASURED figures: W30: Nov 4 - Dec 3, 2026 (UTC), this workspace` | H3 (renders >= 20px), default text color | >= 4.5:1 |
| Lakeview live tile | Description `LIVE: latest gateway calls, last 60 min, this workspace` (amended 2026-12-17). The W30 page strip does not apply to it: add "(live tile excluded)" to the strip only when the live tile shares a page with W30 figures; a live-only page carries no W30 text at all. Empty state: page note must say what an empty table means | as above | - |
| App, panel method line | Second line of the method text under the number, its own line: `W30: Nov 4 - Dec 3, 2026 (UTC)` | 20px, slate-text #4A5D68 | 6.87 on white, 6.42 on surface |
| App, header chip | Right side of the navy header bar, after the wordmark: `Data window W30: Nov 4 - Dec 3, 2026 (UTC)`; hidden under 1024px (method lines remain) | 20px, #F9F7F4 on navy | 12.71 |
| App, accessibility | Number `aria-describedby` points to the method line that includes the window, so screen readers read source and window | - | - |
| Slides (S5) | Bottom-left footer, same line as the MEASURED badge: `MEASURED · <source> · W30: Nov 4 - Dec 3, 2026 (UTC)`; alt text ends with the window | 20px min, slate-text | 6.87 on white |
| Dark canvas | Method line and header chip in muted #9FB3BF | 20px | 6.26 on navy |

The section 3 footnote row (16px, "not needed at 10 ft") does not apply to the W30 string: the window is part of the claim and must be readable at the booth.

### 6.7 PROXY label and agent-run copy (task PM-DES-AGENT-RUN-COPY-20261224, decision D-AGENT-RUN-THRESHOLDS; added 2026-12-25)

Binding for @data-analyst (agent-run dashboard page, Genie), @app-developer and @designer (S5 slides).

PROXY: use for every agent-run figure computed on the session proxy (`claim_label = 'PROXY'` in `cdm_tmforum.tokenomics.tokenomics_agent_run_metrics`). It replaces MEASURED on those figures; never show both on one number.

| Element | PROXY |
| --- | --- |
| Badge text | `PROXY` (uppercase, semibold, 0.04em tracking) |
| Badge shape | Outline pill, tint #E6EEF2 fill, 2px dotted navy #1B3139 border (13.59:1 vs white), navy text (11.57:1 on tint) |
| Icon (Lucide 1.5px, 24px) | `layers` |
| Badge size | 20px text, 32px pill height, 12px horizontal padding (same as MEASURED) |
| Number color | navy #1B3139 |
| Method line | 20px slate-text, exact text: `Session proxy, Unity Gateway usage, this workspace. W30: Nov 4 - Dec 3, 2026 (UTC)` |
| Dark canvas | Outline pill, 2px dotted #9FB3BF border, #F9F7F4 text on navy (12.71:1) |

It differs from MEASURED (solid navy fill, `database`), LIVE (white fill, solid border, `activity`) and ILLUSTRATIVE (dashed amber, `sliders-horizontal`) in fill, border style and icon, so color is never the only cue.

Lakeview: first word of the widget description is `PROXY:` followed by the method line. Dollar tiles add a second sentence `Subset of token spend; do not add.` Genie: start agent-run answers with "Session proxy (PROXY):".

Agent-run tile copy (exact strings; tile titles at most 4 words, axis labels at most 3):

| Measure | Tile title | Value display | Caption (24px slate-text) |
| --- | --- | --- | --- |
| run_count | Agent runs | count | Sessions, not traces |
| cost_per_run_p50 / p90 | Cost per run | `$1.11 median · $11.10 p90` style | List price, subset of token spend |
| cost_per_successful_run | Cost per success | $ value | All run cost / runs with no errors |
| steps_per_run_p50 / p90 | Steps per run | `58 median · 157 p90` style | One gateway call = one step |
| runaway_run_rate | Runaway runs | % | `Monitoring rate vs W30 baseline. Not waste.` |
| runaway_cost_share | Spend in longest runs | % | `Cost concentration. Not savings.` |
| retry_storm_rate | Retry storms | text `Not yet observed` (never 0%) | `Signal pending retry data` |
| tool_calls_per_run_p50 | Tool calls per run | text `Not reported` (never 0, never bare n/a) | `Needs trace table` |
| reasoning_token_share | Reasoning share | % plus `of N reporting runs` | `Only runs that report reasoning tokens` |

Rules:
* Banned on the agent-run page: "waste" as a heading or value label, "savings", "avoidable", "save", any annualized figure, and "ESTIMATE" (ESTIMATE is reserved for the app live-cost label, D-APP-LIVE-COST).
* Never sum or place W30 and LIVE values in one tile (D-MV-W30-ONLY). LIVE-window aggregates use the PROXY badge with method line `Session proxy, this workspace. Since Dec 4, 2026 (UTC)`; the LIVE badge stays per-call only.
* Text values (`Not yet observed`, `Not reported`) render at 40px or larger in slate-text #4A5D68 (6.87:1), not navy, so they cannot be read as a number.
* The thresholds `> 240 steps or > 83M tokens` appear once, in the Runaway runs tile description.

## 7. Review protocol

@designer reviews each build at sprint exit: screenshot at 1920x1080, viewed at 25% scale (simulates 10 ft), plus a deuteranopia simulation. Findings are filed as binding agent_tasks to the owning persona (@data-analyst for dashboards/Genie, @app-developer for apps, @devops for landing page) with code prefix DESIGN-FIX-.
