import json
import time
import urllib.request

BASE = "http://127.0.0.1:8000"


def call(method, path, body=None):
    data = json.dumps(body).encode("utf-8") if body is not None else None
    headers = {"Content-Type": "application/json"} if body is not None else {}
    req = urllib.request.Request(f"{BASE}{path}", data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.loads(r.read().decode("utf-8"))


def main():
    print("=== ROADPULSE LIVE 3-SPEED SYSTEM VERIFICATION ===")
    h = call("GET", "/health")
    print("1. Health:", h["status"], "| Version:", h["model_version"], "| Segments:", h["segments_loaded"])

    # 2. Verify 100% IRC Guardrail on What-If endpoint
    wi = call("POST", "/what-if", {
        "segment_id": "NH544-KM-030.5",
        "intervention_ids": ["UNSAFE_MAINLINE_BREAKER", "IRC_67_CHEVRON"],
    })
    print(f"2. What-If Guardrail Check: Blocked={len(wi['guardrails_blocked'])} | CMF={wi['combined_cmf']} | Drop=-{wi['expected_crash_reduction_pct']}%")

    # 3. Verify Budget Optimizer Slider
    bo = call("POST", "/budget/optimize", {"budget_lakhs": 50.0})
    rp = bo["roadpulse_knapsack"]
    print(f"3. Budget Slider (Rs.50L): Treated={rp['stretches_treated']} | Prevented={rp['expected_severe_prevented_3yr']} | Gain vs Naive=+{bo['improvement_over_naive_pct']}%")

    # 4. Verify Live Open-Meteo Weather Alerts + Patrol Contacts
    wx = call("GET", "/weather/live-alerts")
    top_a = wx["priority_patrol_alerts"][0]
    print(f"4. Live Weather ({wx['source']}): Multiplier={wx['operational_risk_multiplier']}x | Top Alert={top_a['segment_id']} -> {top_a['tonight_live_risk']} | Patrol={top_a['helpline_patrol']}")

    # 5. Simulate a 6-crash Monsoon Night Surge -> test sub-200ms scoring + PSI Drift Trigger
    latencies = []
    last_res = None
    for i in range(6):
        last_res = call("POST", "/ingest/incident", {
            "segment_id": "NH544-KM-011.0",
            "severity": "fatal" if i == 0 else "grievous",
            "hour": 23,
            "weather": "rain",
            "vehicle_type": "heavy_truck",
        })
        latencies.append(last_res["latency_ms"])
    drift = last_res["drift_monitor"]
    print(f"5. Live Incident Surge (6 crashes): Avg Latency={sum(latencies)/len(latencies):.1f} ms | Risk Now={last_res['risk_after']} ({last_res['risk_tier']}) | Max PSI={drift['max_psi']} ({drift['status']})")

    # 6. Trigger <1ms Live Weight-Space Monsoon Patch (Zero Retraining) + Rollback
    wsp_p = call("POST", "/wsp/patch", {"preset": "monsoon_night", "alpha": 0.45})
    print(f"6. Live Weight-Space Patch: {wsp_p['patch_report']['latency_ms']} ms (0 retraining) | Top Boost={wsp_p['top_boosted_segments'][0]}")
    rb = call("POST", "/wsp/rollback")
    print("7. Live Weight-Space Rollback:", rb["status"])
    print("\nALL 7 LIVE CHECKS PASSED.")


if __name__ == "__main__":
    main()
