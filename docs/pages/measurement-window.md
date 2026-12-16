---
asset_code: PAGE-MEASUREMENT-WINDOW
domain: domains/b7f5ab5c-2ba3-44ac-a3b5-5457c3c38b1b (label 'Lakelink Wireless' per D-DOMAIN; content says Lakelink Mobile)
page_id: 03caaf48-4966-4d05-80c5-577049c27d11 (DRAFT, created 2026-12-13 by @doc-sme, S1-DOC-W30-REMEASURE)
title: Measurement window (W30 booth window)
description: The fixed 30-day UTC window, Nov 4 to Dec 3 2026, that every Lakelink Mobile booth KPI, tile and Page is measured on.
synonyms: W30, booth window, measurement window, D-BOOTH-WINDOW, MEASURED window
source_links: system.ai_gateway.usage, system.billing.usage
related_links: cdm_tmforum.tokenomics.tokenomics_spend_metrics, cdm_tmforum.tokenomics.tokenomics_routing_metrics, cdm_tmforum.tokenomics.tokenomics_w30_usage_agg, cdm_tmforum.tokenomics.tokenomics_w30_endpoint_cost_daily
---

## Definition
The measurement window (W30) is the single closed, frozen 30-day window that every MEASURED figure in the Lakelink Mobile AI Tokenomics and Model Governance Hub is computed on: [2026-11-04 00:00, 2026-12-04 00:00) UTC, shown on surfaces as "W30: Nov 4 - Dec 3, 2026 (UTC)".

* Usage filter: Unity Gateway usage (`system.ai_gateway.usage`) for this workspace only, `event_time` inside W30.
* Spend filter: billing `usage_date >= 2026-11-04 AND < 2026-12-04` (UTC), list price.
* W30 is frozen. It moves only by a new @pm decision, and then every KPI, tile and Page is re-measured in the same change.
* Rolling windows (for example "last 30 days" or `current_date - 30`) are not used on booth surfaces, because they give a different number every day.
* Figures after the window (from 2026-12-04 00:00 UTC) carry the LIVE label with an as-of timestamp. They are never added to, averaged with, or shown as a share of W30 totals.

## Business use
Lakelink Mobile uses one fixed window so that the dashboard, the Genie space, the app and these Pages all show the same numbers for the same question. A rolling window made the same 30 days read 609,814 requests on one surface and 609,922 on another, and $5,115.26 versus $5,115.42 for spend. Fixing the window removes that drift and lets finance tie every booth figure back to raw billing.

## How it is measured
The W30 KPI metric views read frozen W30 snapshots only:

* `cdm_tmforum.tokenomics.tokenomics_spend_metrics` (dimension `in_booth_window_w30`; measures `request_count`, `total_tokens`, `total_ai_spend_usd`, `all_serving_spend_usd`)
* `cdm_tmforum.tokenomics.tokenomics_routing_metrics`

Both views read the snapshots `cdm_tmforum.tokenomics.tokenomics_w30_usage_agg` and `cdm_tmforum.tokenomics.tokenomics_w30_endpoint_cost_daily`. Canonical W30 values, re-checked with MEASURE() on 2026-12-13:

| Measure | W30 value |
| --- | --- |
| Requests | 609,922 |
| Tokens | 8,770,949,605 |
| Total AI spend (serving_type FOUNDATION_MODEL, list price) | $5,115.42 |
| All serving spend (all serving types, not the KPI scope) | $8,734.12 |
| Frontier share of model requests (model tier rule v1) | 10.56% |
| Frontier share of tokens | 72.5% |

The workspace filter is required. Without it, the account-wide usage table returns a much larger figure that must never be shown.

Sources: decisions D-BOOTH-WINDOW (2026-12-05, amended 2026-12-06) and D-MV-W30-ONLY (2026-12-09) on the project task board; Databricks docs on AI Gateway usage tracking and billing system tables.
