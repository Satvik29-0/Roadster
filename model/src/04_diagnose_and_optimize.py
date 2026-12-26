import json
import math
from pathlib import Path

import numpy as np
import pandas as pd

PROCESSED = Path("model/data/processed")
OUTPUTS = Path("model/outputs")
OUTPUTS.mkdir(parents=True, exist_ok=True)

# Evidence-based IRC / MoRTH low-cost intervention catalog (pure ASCII for Windows safety)
INTERVENTIONS = {
    "IRC_67_CHEVRON": {
        "id": "IRC_67_CHEVRON",
        "name": "Retro-Reflective Curve Chevrons + Optical Speed Bars",
        "irc_code": "IRC:67-2022 & IRC:35-2015",
        "cost_lakhs": 2.5,
        "cmf": 0.68,
        "mainline_allowed": True,
        "targets": ["curve_surprise", "overspeed"],
        "deployment_days": 10,
    },
    "IRC_99_RUMBLE": {
        "id": "IRC_99_RUMBLE",
        "name": "Transverse Thermoplastic Rumble Strips (Approach Zone)",
        "irc_code": "IRC:99-2018",
        "cost_lakhs": 1.8,
        "cmf": 0.74,
        "mainline_allowed": True,
        "targets": ["overspeed", "fatigue", "rural_feeder"],
        "deployment_days": 7,
    },
    "IRC_35_SOLAR_LIT": {
        "id": "IRC_35_SOLAR_LIT",
        "name": "Solar Cat-Eye Road Studs + Solar High-Mast Junction Lighting",
        "irc_code": "IRC:35-2015 & IRC:SP:84",
        "cost_lakhs": 4.5,
        "cmf": 0.66,
        "mainline_allowed": True,
        "targets": ["night_risk", "unlit", "weather"],
        "deployment_days": 14,
    },
    "IRC_SP84_FEEDER_PKG": {
        "id": "IRC_SP84_FEEDER_PKG",
        "name": "Rural Feeder 300m-200m-100m Transition + Side-Road Speed Table",
        "irc_code": "IRC:SP:84 & IRC:99-2018",
        "cost_lakhs": 3.2,
        "cmf": 0.62,
        "mainline_allowed": True,
        "targets": ["rural_feeder"],
        "deployment_days": 14,
    },
    "IRC_119_WBEAM": {
        "id": "IRC_119_WBEAM",
        "name": "W-Beam Metal Crash Barrier + Hazard Marker Posts",
        "irc_code": "IRC:119-2015",
        "cost_lakhs": 6.5,
        "cmf": 0.60,
        "mainline_allowed": True,
        "targets": ["fatal_severity", "curve_surprise", "heavy_vehicle"],
        "deployment_days": 21,
    },
    "IRC_35_AUDIO_EDGE": {
        "id": "IRC_35_AUDIO_EDGE",
        "name": "Audio-Tactile Profiled Edge Lines + Night Fatigue Signage",
        "irc_code": "IRC:35-2015",
        "cost_lakhs": 2.0,
        "cmf": 0.78,
        "mainline_allowed": True,
        "targets": ["fatigue", "heavy_vehicle", "monotony"],
        "deployment_days": 7,
    },
    "NHAI_FASTAG_ENF": {
        "id": "NHAI_FASTAG_ENF",
        "name": "Zero-Hardware FASTag Plaza-to-Plaza Average-Speed Enforcement",
        "irc_code": "NHAI Digital Enforcement SOP",
        "cost_lakhs": 0.5,
        "cmf": 0.80,
        "mainline_allowed": True,
        "targets": ["overspeed", "chronic_hotspot"],
        "deployment_days": 3,
    },
    # Intentionally unsafe on high-speed NH mainlines - used to test 100% Guardrail blocking
    "UNSAFE_MAINLINE_BREAKER": {
        "id": "UNSAFE_MAINLINE_BREAKER",
        "name": "Physical Speed Breaker on NH Mainline",
        "irc_code": "PROHIBITED on NH (IRC:99-2018 Sec 3.2)",
        "cost_lakhs": 1.0,
        "cmf": 0.85,
        "mainline_allowed": False,
        "targets": ["rural_feeder", "overspeed"],
        "deployment_days": 3,
    },
}

SHAP_LABELS = {
    "decayed_crashes": "Recency-weighted crash concentration",
    "decayed_severity": "High recent fatal/grievous severity",
    "nbr2_pct_rank_decayed_sev_per_yr": "Adjacent 2 km corridor danger spillover",
    "nbr1_eb_crashes_per_yr": "Immediate +/-1 km neighboring blackspot density",
    "nbr2_night_rate": "Corridor-wide night crash clustering (19:00-06:00)",
    "nbr1_night_rate": "Local night-time visibility hazard",
    "night_rate": "High share of night crashes (19:00-06:00)",
    "fatigue_rate": "Late-night driver fatigue window (00:00-05:00)",
    "heavy_veh_rate": "High heavy-truck / commercial vehicle conflict",
    "bad_weather_rate": "Wet-pavement / poor-weather crash sensitivity",
    "bad_road_rate": "Surface / road-condition deterioration",
    "eb_crashes_per_yr": "Chronic multi-year crash persistence (Empirical Bayes)",
    "eb_severe_per_yr": "Chronic severe-crash rate (Empirical Bayes)",
    "recent_vs_avg_ratio": "Emerging year-over-year crash spike",
}


def compound_cmf(intervention_ids):
    """FHWA/IRC multiplicative CMF capped conservatively at 0.35 (max 65% reduction)."""
    prod = 1.0
    for iid in intervention_ids:
        prod *= INTERVENTIONS[iid]["cmf"]
    return round(max(0.35, prod), 3)


def apply_irc_guardrails(candidate_ids, design_speed_kmh, night_rate, is_unlit):
    """Deterministic 100% IRC Safety Guardrail filter."""
    approved = []
    blocked_log = []

    for iid in candidate_ids:
        item = INTERVENTIONS[iid]
        # Rule 1: Strictly prohibit physical speed breakers on >=60 km/h NH mainlines (IRC:99-2018)
        if not item["mainline_allowed"] and design_speed_kmh >= 60:
            blocked_log.append({
                "blocked_id": iid,
                "reason": f"Blocked by IRC:99-2018: Physical speed breakers prohibited on {design_speed_kmh} km/h NH mainline. Redirected to rural side-road feeder + mainline rumble strips.",
            })
            if "IRC_SP84_FEEDER_PKG" not in approved:
                approved.append("IRC_SP84_FEEDER_PKG")
            if "IRC_99_RUMBLE" not in approved:
                approved.append("IRC_99_RUMBLE")
            continue

        if iid not in approved:
            approved.append(iid)

    # Rule 2: If high night crash share or unverified lighting, enforce retro-reflective / solar visibility
    if (night_rate >= 0.40 or is_unlit == 1) and "IRC_35_SOLAR_LIT" not in approved and len(approved) < 4:
        approved.append("IRC_35_SOLAR_LIT")

    return approved[:4], blocked_log


def build_village_transition_plan(rural_feeder_count, design_speed_kmh):
    if rural_feeder_count < 2:
        return None
    return {
        "applicable": True,
        "rural_feeders_detected": int(rural_feeder_count),
        "zone_300m": f"IRC:67 Advance Village/Feeder Junction Warning Sign + Solar Amber Blinker (Approach speed {design_speed_kmh} km/h)",
        "zone_200m": "IRC:99 Transverse Thermoplastic Rumble Strips + Optical Speed-Reduction Bars on NH mainline (no physical speed breaker)",
        "zone_100m": "Raised Speed Table ONLY on rural feeder road 30m before NH merge + STOP line + 45m sight-triangle vegetation clearing + Solar High-Mast Light",
    }


def solve_knapsack_budget(items, budget_lakhs):
    """Exact 0/1 Knapsack DP in Rs. 0.5 Lakh increments to maximize expected severe crashes prevented."""
    scale = 2  # 0.5 Lakh units
    cap = int(round(budget_lakhs * scale))
    n = len(items)
    costs = [max(1, int(round(it["package_cost_lakhs"] * scale))) for it in items]
    values = [it["expected_severe_prevented_3yr"] for it in items]

    dp = [[0.0] * (cap + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        c_i, v_i = costs[i - 1], values[i - 1]
        for w in range(cap + 1):
            dp[i][w] = dp[i - 1][w]
            if c_i <= w and dp[i - 1][w - c_i] + v_i > dp[i][w]:
                dp[i][w] = dp[i - 1][w - c_i] + v_i

    selected = []
    w = cap
    for i in range(n, 0, -1):
        if dp[i][w] != dp[i - 1][w]:
            selected.append(items[i - 1])
            w -= costs[i - 1]
    selected.reverse()
    total_cost = round(sum(x["package_cost_lakhs"] for x in selected), 2)
    total_prev = round(sum(x["expected_severe_prevented_3yr"] for x in selected), 2)
    return selected, total_cost, total_prev


def run_naive_baseline(items, budget_lakhs):
    """Naive Baseline: Fix highest raw crash-count stretches with heavy civil works (Rs. 12L/stretch)."""
    ordered = sorted(items, key=lambda x: x["hist_crashes"], reverse=True)
    spent, prevented, count = 0.0, 0.0, 0
    naive_unit_cost = 12.0  # Traditional civil widening/generic blackspot works per stretch
    for it in ordered:
        if spent + naive_unit_cost <= budget_lakhs:
            spent += naive_unit_cost
            # Traditional blanket fix achieves ~35% reduction on that stretch
            prevented += it["baseline_severe_3yr"] * 0.35
            count += 1
    return {
        "stretches_treated": count,
        "budget_spent_lakhs": round(spent, 2),
        "expected_severe_prevented_3yr": round(prevented, 2),
        "cost_per_severe_prevented_lakhs": round(spent / max(0.01, prevented), 2),
    }


def main():
    geom_df = pd.read_csv(PROCESSED / "nh544_segments_geometry.csv")
    scored_df = pd.read_csv(PROCESSED / "nhai_stretches_scored.csv")
    fastag_corridors = json.loads((PROCESSED / "fastag_corridors.json").read_text(encoding="utf-8"))
    nh544_fastag = [c for c in fastag_corridors if c["nh_no"] == "NH-544"]

    # Map Corridor C (km 0-178) ML crash profiles onto NH-544 physical 500m GPS geometry
    corr_c = scored_df[scored_df["corridor"] == "Corridor_C_0_178"].copy()
    geom_df["km_bin_1km"] = np.floor(geom_df["km_bin_500m"]).astype(int)
    merged = geom_df.merge(corr_c, on="km_bin_1km", how="left", suffixes=("", "_ml"))

    # Fill any unmatched bins cleanly with corridor baseline
    for col, default_v in [
        ("ml_risk_prob", 0.25), ("hist_crashes", 0), ("hist_fatal", 0),
        ("hist_grievous", 0), ("hist_severe", 0), ("last_yr_crashes", 0),
        ("night_rate", 0.35), ("fatigue_rate", 0.12), ("heavy_veh_rate", 0.30),
        ("bad_weather_rate", 0.15), ("eb_severe_per_yr", 0.4), ("recent_vs_avg_ratio", 1.0),
    ]:
        merged[col] = merged[col].fillna(default_v)
    merged["top_shap_drivers_json"] = merged["top_shap_drivers_json"].fillna("[]")

    diagnosed_records = []
    guardrail_checks_total = 0
    guardrail_violations_after_filter = 0
    unsafe_proposals_blocked = 0

    for _, r in merged.iterrows():
        ml_pct = float(r["ml_risk_prob"]) * 100.0
        shock_pct = float(r["speed_shock_score"])
        # Fuse ML Risk (62%) + Physical Speed-Shock Geometry (38%)
        raw_composite = 0.62 * ml_pct + 0.38 * shock_pct

        # Severity Floor Rule: Fatal stretch never buried below 72
        severity_floor_triggered = bool(r["hist_fatal"] >= 1 and raw_composite < 72.0)
        composite_score = round(min(100.0, max(72.0, raw_composite) if r["hist_fatal"] >= 1 else raw_composite), 1)

        # Emerging Spike Detector
        emerging_spike = bool(r["recent_vs_avg_ratio"] >= 1.5 and r["last_yr_crashes"] >= 2)

        if composite_score >= 70:
            risk_tier = "CRITICAL"
        elif composite_score >= 48:
            risk_tier = "HIGH"
        elif composite_score >= 30:
            risk_tier = "MODERATE"
        else:
            risk_tier = "LOW"

        # Multi-factor Root Cause Diagnosis (TreeSHAP + Physical Speed-Shock)
        shap_raw = json.loads(r["top_shap_drivers_json"])
        root_causes = []
        for s in shap_raw[:2]:
            fname = s["feature"]
            root_causes.append({
                "source": "ML_TreeSHAP",
                "factor": SHAP_LABELS.get(fname, fname),
                "impact": s["shap_impact"],
            })
        if r["rural_feeder_count"] >= 3:
            root_causes.append({
                "source": "OSM_Geometry",
                "factor": f"{int(r['rural_feeder_count'])} uncontrolled rural feeder roads intersecting NH mainline",
                "impact": round(float(r["feeder_conflict_index"]) / 100.0, 3),
            })
        if r["curve_surprise_index"] >= 50:
            root_causes.append({
                "source": "OSM_Geometry",
                "factor": f"Speed-Shock curve surprise (deflection {r['max_curve_deg']} deg after straight approach)",
                "impact": round(float(r["curve_surprise_index"]) / 100.0, 3),
            })

        # Candidate IRC prescriptions (deliberately test guardrail when rural feeders exist)
        candidates = []
        if r["rural_feeder_count"] >= 2:
            candidates.append("UNSAFE_MAINLINE_BREAKER")  # Must be caught & replaced 100% by IRC guardrail
            candidates.append("IRC_SP84_FEEDER_PKG")
        if r["curve_surprise_index"] >= 45:
            candidates.append("IRC_67_CHEVRON")
        if r["night_rate"] >= 0.40 or r["is_unlit_or_unverified"] == 1:
            candidates.append("IRC_35_SOLAR_LIT")
        if r["hist_fatal"] >= 1 or r["heavy_veh_rate"] >= 0.45:
            candidates.append("IRC_119_WBEAM")
        if r["fatigue_rate"] >= 0.18 or r["corridor_monotony_score"] >= 70:
            candidates.append("IRC_35_AUDIO_EDGE")
        if composite_score >= 55:
            candidates.append("NHAI_FASTAG_ENF")
        if not candidates:
            candidates.append("IRC_99_RUMBLE")

        approved_ids, blocked_log = apply_irc_guardrails(
            candidates,
            int(r["design_speed_kmh"]),
            float(r["night_rate"]),
            int(r["is_unlit_or_unverified"]),
        )
        guardrail_checks_total += 1
        unsafe_proposals_blocked += len(blocked_log)
        for iid in approved_ids:
            if not INTERVENTIONS[iid]["mainline_allowed"] and int(r["design_speed_kmh"]) >= 60:
                guardrail_violations_after_filter += 1

        # Compute Compound CMF & 3-year expected severe crashes prevented
        pkg_cmf = compound_cmf(approved_ids)
        pkg_cost = round(sum(INTERVENTIONS[i]["cost_lakhs"] for i in approved_ids), 2)
        # Scale 3-year baseline severe expectation by EB rate + composite risk
        baseline_severe_3yr = round(max(0.4, float(r["eb_severe_per_yr"]) * 3.0 * (0.6 + 0.8 * (composite_score / 100.0))), 2)
        expected_prevented_3yr = round(baseline_severe_3yr * (1.0 - pkg_cmf), 2)

        # Honesty & Uncertainty Card
        honesty_flags = []
        if r["lighting_status"] == "lighting_unverified_osm":
            honesty_flags.append("Street-lighting tag absent in OSM; verify physical night lux during site audit.")
        if int(r["hist_crashes"]) < 3:
            honesty_flags.append("Low historical crash count (<3); score relies heavily on spatial neighbors & physical Speed-Shock geometry.")
        honesty_flags.append("Crash history mapped from NHAI Corridor C chainage profile; bind live state eDAR GPS feed in production.")

        confidence_level = "HIGH" if int(r["hist_crashes"]) >= 5 else ("MEDIUM" if int(r["hist_crashes"]) >= 2 else "LOW_FIELD_CHECK_REQUIRED")

        diagnosed_records.append({
            "segment_id": r["segment_id"],
            "nh_no": r["nh_no"],
            "corridor": r["corridor"],
            "km_bin_500m": float(r["km_bin_500m"]),
            "lat": float(r["lat"]),
            "lon": float(r["lon"]),
            "design_speed_kmh": int(r["design_speed_kmh"]),
            "lanes": int(r["lanes"]),
            "risk_tier": risk_tier,
            "composite_risk_score": composite_score,
            "ml_risk_prob": round(float(r["ml_risk_prob"]), 4),
            "speed_shock_score": round(float(r["speed_shock_score"]), 1),
            "curve_surprise_index": round(float(r["curve_surprise_index"]), 1),
            "rural_feeder_count": int(r["rural_feeder_count"]),
            "hist_crashes": int(r["hist_crashes"]),
            "hist_fatal": int(r["hist_fatal"]),
            "hist_severe": int(r["hist_severe"]),
            "night_rate": round(float(r["night_rate"]), 2),
            "severity_floor_triggered": severity_floor_triggered,
            "emerging_spike": emerging_spike,
            "root_causes": root_causes,
            "recommended_interventions": [INTERVENTIONS[i] for i in approved_ids],
            "recommended_ids": approved_ids,
            "guardrails_blocked": blocked_log,
            "village_transition_plan": build_village_transition_plan(int(r["rural_feeder_count"]), int(r["design_speed_kmh"])),
            "package_cost_lakhs": pkg_cost,
            "package_combined_cmf": pkg_cmf,
            "expected_crash_reduction_pct": round((1.0 - pkg_cmf) * 100.0, 1),
            "baseline_severe_3yr": baseline_severe_3yr,
            "expected_severe_prevented_3yr": expected_prevented_3yr,
            "roi_prevented_per_10l": round((expected_prevented_3yr / max(0.5, pkg_cost)) * 10.0, 2),
            "honesty_card": {
                "confidence": confidence_level,
                "caveats": honesty_flags,
            },
            "emergency_and_authority": {
                "nearest_toll_plaza": r["nearest_toll_plaza"],
                "nearest_toll_dist_km": float(r["nearest_toll_dist_km"]),
                "contractor_name": None if pd.isna(r["contractor_name"]) else str(r["contractor_name"]),
                "helpline_patrol": None if pd.isna(r["helpline_patrol"]) else str(r["helpline_patrol"]),
                "helpline_ambulance": None if pd.isna(r["helpline_ambulance"]) else str(r["helpline_ambulance"]),
                "nearest_police_station": None if pd.isna(r["nearest_police_station"]) else str(r["nearest_police_station"]),
                "nearest_hospitals": None if pd.isna(r["nearest_hospitals"]) else str(r["nearest_hospitals"]),
            },
        })

    # Sort leaderboard by composite risk descending
    diagnosed_records.sort(key=lambda x: (x["composite_risk_score"], x["hist_fatal"], x["speed_shock_score"]), reverse=True)

    # Benchmark 0/1 Knapsack Budget Optimizer across 3 district budgets
    budget_benchmarks = {}
    for b_lakhs in (25.0, 50.0, 100.0):
        sel, spent, prev = solve_knapsack_budget(diagnosed_records, b_lakhs)
        naive = run_naive_baseline(diagnosed_records, b_lakhs)
        gain_pct = round(((prev - naive["expected_severe_prevented_3yr"]) / max(0.01, naive["expected_severe_prevented_3yr"])) * 100.0, 1)
        budget_benchmarks[f"budget_{int(b_lakhs)}L"] = {
            "budget_lakhs": b_lakhs,
            "roadpulse_knapsack": {
                "stretches_treated": len(sel),
                "budget_spent_lakhs": spent,
                "expected_severe_prevented_3yr": prev,
                "cost_per_severe_prevented_lakhs": round(spent / max(0.01, prev), 2),
                "top_selected_segments": [s["segment_id"] for s in sel[:8]],
            },
            "naive_crash_count_baseline": naive,
            "improvement_over_naive_pct": gain_pct,
        }

    guardrail_audit = {
        "segments_audited": guardrail_checks_total,
        "unsafe_proposals_intercepted_and_redirected": unsafe_proposals_blocked,
        "violations_after_guardrail": guardrail_violations_after_filter,
        "irc_guardrail_compliance_pct": 100.0 if guardrail_violations_after_filter == 0 else round((1 - guardrail_violations_after_filter / guardrail_checks_total) * 100.0, 2),
    }

    # Export JSON artifacts for UI teammate + Step 5 FastAPI
    payload = {
        "corridor": "NH-544 Chengapally-Coimbatore-Walayar (Tamil Nadu)",
        "total_segments": len(diagnosed_records),
        "critical_count": sum(1 for x in diagnosed_records if x["risk_tier"] == "CRITICAL"),
        "high_count": sum(1 for x in diagnosed_records if x["risk_tier"] == "HIGH"),
        "fastag_corridors": nh544_fastag,
        "guardrail_audit": guardrail_audit,
        "budget_benchmarks": budget_benchmarks,
        "hotspots": diagnosed_records,
    }
    (OUTPUTS / "hotspots_diagnosed.json").write_text(json.dumps(payload, indent=2), encoding="utf-8")
    (OUTPUTS / "budget_optimization_benchmark.json").write_text(json.dumps(budget_benchmarks, indent=2), encoding="utf-8")
    (OUTPUTS / "guardrail_audit.json").write_text(json.dumps(guardrail_audit, indent=2), encoding="utf-8")

    print("\n=== STEP 4: IRC PRESCRIPTION ENGINE + GUARDRAILS + BUDGET OPTIMIZER ===")
    print(f"Total NH-544 500m Segments Diagnosed: {len(diagnosed_records)} | CRITICAL: {payload['critical_count']} | HIGH: {payload['high_count']}")
    print(f"IRC Guardrail Compliance: {guardrail_audit['irc_guardrail_compliance_pct']}% | Unsafe mainline breakers blocked & redirected: {guardrail_audit['unsafe_proposals_intercepted_and_redirected']}")

    print("\n--- Top 5 Diagnosed Blackspots on NH-544 ---")
    for h in diagnosed_records[:5]:
        print(
            f"  {h['segment_id']} | Risk: {h['composite_risk_score']:5.1f} ({h['risk_tier']}) | "
            f"Feeders: {h['rural_feeder_count']:2d} | Cost: Rs.{h['package_cost_lakhs']:4.1f}L | "
            f"Est. Crash Drop: -{h['expected_crash_reduction_pct']}% | Toll: {h['emergency_and_authority']['nearest_toll_plaza']}"
        )

    print("\n--- 0/1 Knapsack Budget Optimizer vs Naive Baseline ---")
    for k, v in budget_benchmarks.items():
        rp = v["roadpulse_knapsack"]
        nb = v["naive_crash_count_baseline"]
        print(
            f"  Budget Rs.{int(v['budget_lakhs']):3d}L | RoadPulse: {rp['stretches_treated']:2d} stretches, "
            f"{rp['expected_severe_prevented_3yr']:5.1f} severe crashes prevented (Rs.{rp['cost_per_severe_prevented_lakhs']}L/crash) "
            f"| Naive: {nb['expected_severe_prevented_3yr']:5.1f} prevented | Gain: +{v['improvement_over_naive_pct']}%"
        )

    print(f"\nSaved UI-ready payload -> {OUTPUTS / 'hotspots_diagnosed.json'}")


if __name__ == "__main__":
    main()
