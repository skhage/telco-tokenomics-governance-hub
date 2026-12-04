<!--
DRAFT Discover Page (status: drafted in Lakebase knowledge_assets, asset_code PAGE-TASK-TYPE-ROUTING)
Owner role: @doc-sme | Task: S1-DOC-PAGES-CORE | Drafted: 2026-12-04
Target domain: Lakelink Mobile (root) -- NOT YET CREATED (decision D-DOMAIN). Create as DRAFT once the domain exists.
-->

# Task-type routing

**Domain:** Lakelink Mobile (root)
**State:** DRAFT
**Description:** Choosing a model per request by task or difficulty: easy work to cheaper models, hard work to stronger ones.
**Synonyms:** LLM routing; model routing; smart routing; cost-aware routing

## Definition

Task-type routing chooses a model per request based on the task or its difficulty: easy queries go to cheaper models and hard ones to stronger models, to cut serving cost while keeping quality. RouteLLM is a published example of learned routers between a strong and a weak model.

## Business use

Lakelink Mobile routes classification to the classifier, telco-domain work to the telco model, general work to the open model and complex reasoning to the frontier model.

## How it is measured

Frontier-on-light-task share and routed savings in `cdm_tmforum.tokenomics.tokenomics_routing_metrics` (planned).

## Links to add when the Page is created

**SOURCE**
* https://arxiv.org/abs/2406.18665
* Project plan: resources/project_plan.md
* https://docs.databricks.com/aws/en/ai-gateway/index/

**RELATED_ASSETS**
* cdm_tmforum.tokenomics.tokenomics_routing_metrics (planned)
* Page: AI Gateway route (default vs optimized)
