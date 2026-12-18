-- Lakelink Mobile AI Tokenomics Hub: frozen W30 showback snapshot (DE-SHOWBACK-W30-SNAPSHOT-20261213, @data-engineer 2026-12-18).
-- W30 = usage_date 2026-11-04..2026-12-03 UTC (D-BOOTH-WINDOW). Re-run only on a new @pm W30 decision.
-- Run as a member of telco-builders: owner_key is captured with builder-level masking and then protected by a column mask.
-- [telco_project=tokenomics_governance_hub]

CREATE OR REPLACE FUNCTION ${catalog}.${schema}.tokenomics_mask_owner_key(
  owner_key STRING COMMENT 'Frozen owner_key captured with builder-level masking (sp-/user- hashed key or team tag).',
  attribution_source STRING COMMENT 'attribution_source of the same row; only masked_requester and masked_run_as rows carry a hashed key.')
RETURNS STRING
COMMENT 'Lakelink Mobile AI Tokenomics Hub: UC column mask for frozen snapshots that store builder-level owner keys. telco-builders see the hashed key; everyone else sees Lakelink Mobile user / Lakelink Mobile service, the same output tokenomics_mask_requester gives non-builders (PR-1). [telco_project=tokenomics_governance_hub]'
RETURN CASE
  WHEN owner_key IS NULL THEN NULL
  WHEN is_account_group_member('telco-builders') THEN owner_key
  WHEN attribution_source IN ('masked_requester','masked_run_as') THEN
    CASE WHEN owner_key LIKE 'sp-%' THEN 'Lakelink Mobile service' ELSE 'Lakelink Mobile user' END
  ELSE owner_key END;
SET TAG ON FUNCTION ${catalog}.${schema}.tokenomics_mask_owner_key telco_project = tokenomics_governance_hub;

CREATE OR REPLACE TABLE ${catalog}.${schema}.tokenomics_w30_showback_snapshot
COMMENT 'Lakelink Mobile AI Tokenomics Hub. Frozen W30 snapshot (D-BOOTH-WINDOW) of tokenomics_showback_v: FOUNDATION_MODEL pay-per-token showback (not chargeback). Same columns and grain as the view. owner_key is protected by column mask tokenomics_mask_owner_key (PR-1); billed_endpoint already aliased (PR-2). Real usage only, no synthetic rows. [telco_project=tokenomics_governance_hub]'
AS SELECT * FROM ${catalog}.${schema}.tokenomics_showback_v
WHERE usage_date >= DATE'2026-11-04' AND usage_date < DATE'2026-12-04';

-- Column comments are copied from tokenomics_showback_v with the suffix ' Frozen W30 value.' (see the live table).
ALTER TABLE ${catalog}.${schema}.tokenomics_w30_showback_snapshot ALTER COLUMN owner_key SET MASK ${catalog}.${schema}.tokenomics_mask_owner_key USING COLUMNS (attribution_source);
ALTER TABLE ${catalog}.${schema}.tokenomics_w30_showback_snapshot SET TAGS ('telco_project' = 'tokenomics_governance_hub');

-- Tie-out (2026-12-18): 700 rows; cost_usd 5,115.423178 total; TOKEN 3,174.395265 (Allocated 2,907.431560 + Unattributed 266.963705 + Unpriced 0); COMPUTE_TIME 1,941.027913; EXCEPT ALL vs view = 0 both ways.
