# src/metric_views

Unity Catalog metric view definitions (YAML/SQL) for Lakelink Mobile tokenomics KPIs.
Owner: @doc-sme. Every view is tagged `telco_project = tokenomics_governance_hub` and lives in `cdm_tmforum.tokenomics`.
Dashboards and Genie spaces consume these views; they do not redefine KPIs.

Placeholders: `${booth_window_start}` (2026-11-04, inclusive) and `${booth_window_end}` (2026-12-04, exclusive) map to the bundle variables of the same name in `bundle/databricks.yml` (canonical booth window W30, D-BOOTH-WINDOW; S1-DEVOPS-W30-PARAM). Substitute them before running `CREATE OR REPLACE VIEW ... WITH METRICS LANGUAGE YAML`. When @pm moves W30, change only the two bundle variables and re-measure every KPI in the same change.
