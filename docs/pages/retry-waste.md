<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-RETRY-WASTE)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Error and retry waste

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Spend and capacity lost to failed model requests and the retries they trigger, found from gateway response status.
**Synonyms:** error waste; failed request cost; retry cost

## Definition

Error and retry waste is the spend and capacity lost to failed requests and the retries they trigger, identified from the response status in gateway usage records.

## Business use

High error rates on a model point to misconfiguration, rate limits or a wrong model choice, and inflate the effective cost per successful outcome. MEASURED, this workspace, system.ai_gateway.usage, last 30 days as of 2026-12-04 (decision D-SCALE-CLAIMS): the overall error rate was 1.33%.

## How it is measured

Error rate and error/retry waste in `cdm_tmforum.tokenomics.tokenomics_routing_metrics` and `cdm_tmforum.tokenomics.tokenomics_model_quality_metrics` (both planned).

## Links to add when the Page is created

**SOURCE**
* https://docs.databricks.com/aws/en/ai-gateway/usage-tracking/
* https://www.finops.org/wg/finops-for-ai-overview/
* Decision D-SCOPE-REAL-USAGE
* Decision D-SCALE-CLAIMS

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_routing_metrics (planned)
* cdm_tmforum.tokenomics.tokenomics_model_quality_metrics (planned)
