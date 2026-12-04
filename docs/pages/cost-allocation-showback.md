<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-COST-ALLOCATION-SHOWBACK)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Cost allocation and showback

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Apportioning AI cost to the teams and use cases that drive it; showback reports it, chargeback bills it.
**Synonyms:** showback; chargeback; cost attribution; AI cost allocation

## Definition

Cost allocation apportions costs to those responsible for them using tags, labels and metadata. Showback reports allocated cost to teams for awareness; chargeback charges it to their P&L. FinOps guidance for AI recommends starting with showback.

## Business use

Lakelink Mobile shows AI spend by team, project and use case from request and service tags. No budgets are used (CEO directive #10).

## How it is measured

Spend dimensions (service tags, request tags / usage context) in `cdm_tmforum.tokenomics.tokenomics_spend_metrics` (planned). Cost is list price only: billed DBUs x list price, allocated per endpoint-day pro rata by total tokens; unbilled traffic is shown as unpriced, never zero-cost (CFO-Q-20261203-1).

## Links to add when the Page is created

**SOURCE**
* https://framework.finops.org/framework/capabilities/allocation/
* https://framework.finops.org/assets/terminology/
* https://www.finops.org/wg/finops-for-ai-overview/
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_spend_metrics (planned)
* system.ai_gateway.usage
* system.billing.usage
* system.billing.list_prices
