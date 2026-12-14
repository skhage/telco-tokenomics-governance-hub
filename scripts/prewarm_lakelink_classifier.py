"""Lakelink Mobile AI Hub - pre-warm and keep-alive for the lakelink-classifier endpoint.

Why: lakelink-classifier (Small CPU, scale_to_zero_enabled=True) takes 35-80 s to answer
its first call after scaling to zero (79.5 s measured 2026-12-13). The lakelink-mobile-ai-hub
Optimized route has a ~5 s round-trip budget, so a cold classifier breaks the booth demo.
Warm calls take ~0.11-0.14 s.

Reuse check (BUILT-IN FIRST): the built-in option is turning scale-to-zero off on the
endpoint. It is kept as the booth-day option (see below) but not left on permanently,
because it bills ~2.0-2.6 DBU per hour around the clock (~$3.4-$4.3/day at $0.07/DBU list).
This script uses the endpoint's own invocation API only; no new endpoint, job or table.

Booth runbook:
  1. 5 minutes before the booth opens, run this file (or: python prewarm_lakelink_classifier.py).
     It retries until the endpoint answers in under 2 s.
  2. During the booth, run it with --keepalive (pings every 10 min; scale-to-zero needs
     ~30 min idle, so the endpoint stays warm). Stop it when the booth closes.
  Booth-day alternative: set scale_to_zero_enabled=false (Small) in the morning and true
  again at close. The CEO/presenter does this interactively.

Tag: telco_project = tokenomics_governance_hub
"""
import sys
import time

import requests
from databricks.sdk import WorkspaceClient

ENDPOINT = "lakelink-classifier"
PAYLOAD = {"dataframe_records": [{"prompt": "Classify this ticket: customer reports no LTE signal near tower 4471 since this morning."}]}
WARM_SECONDS = 2.0
KEEPALIVE_INTERVAL = 600  # 10 minutes


def ping(w: WorkspaceClient, timeout: int = 180) -> float:
    headers = w.config.authenticate()
    headers["Content-Type"] = "application/json"
    url = f"{w.config.host}/serving-endpoints/{ENDPOINT}/invocations"
    start = time.time()
    r = requests.post(url, headers=headers, json=PAYLOAD, timeout=timeout)
    r.raise_for_status()
    return time.time() - start


def prewarm(w: WorkspaceClient, max_attempts: int = 10) -> None:
    for attempt in range(1, max_attempts + 1):
        try:
            secs = ping(w)
            print(f"attempt {attempt}: {secs:.2f}s")
            if secs < WARM_SECONDS:
                print("lakelink-classifier is warm")
                return
        except Exception as e:  # cold start can time out or 5xx
            print(f"attempt {attempt}: {type(e).__name__}: {e}")
            time.sleep(15)
    raise RuntimeError("lakelink-classifier did not warm up")


if __name__ == "__main__":
    w = WorkspaceClient()
    prewarm(w)
    if "--keepalive" in sys.argv:
        while True:
            time.sleep(KEEPALIVE_INTERVAL)
            try:
                print(f"keepalive: {ping(w):.2f}s")
            except Exception as e:
                print(f"keepalive failed: {e}; re-warming")
                prewarm(w)
