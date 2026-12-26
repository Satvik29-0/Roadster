import json
import math
import re
from collections import defaultdict
from pathlib import Path
import numpy as np
import pandas as pd

RAW = Path("model/data/raw")
PROCESSED = Path("model/data/processed")
PROCESSED.mkdir(parents=True, exist_ok=True)


def haversine_m(lat1, lon1, lat2, lon2):
    r = 6371000.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp = math.radians(lat2 - lat1)
    dl = math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(min(1.0, math.sqrt(a)))


def bearing_deg(lat1, lon1, lat2, lon2):
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dl = math.radians(lon2 - lon1)
    y = math.sin(dl) * math.cos(p2)
    x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl)
    return (math.degrees(math.atan2(y, x)) + 360.0) % 360.0


def angle_diff_deg(b1, b2):
    d = abs(b1 - b2) % 360.0
    return 360.0 - d if d > 180.0 else d


def parse_toll_plazas():
    path = RAW / "india_toll_plazas.json"
    plazas = json.loads(path.read_text(encoding="utf-8"))
    cleaned = []
    for p in plazas:
        try:
            lat = float(p.get("latitude"))
            lon = float(p.get("longitude"))
        except (TypeError, ValueError):
            continue
        if not (6.0 <= lat <= 38.0 and 68.0 <= lon <= 98.0):
            continue
        nh_raw = str(p.get("nh_no") or "").strip().upper()
        m = re.search(r"(\d+[A-Z]?)", nh_raw)
        nh_norm = f"NH-{m.group(1)}" if m else nh_raw
        state = str(p.get("state_name") or "").strip()
        if nh_norm == "NH-47" and lat < 13.5:
            nh_norm = "NH-544"
        cleaned.append({
            "tollplaza_id": p.get("tollplaza_id"),
            "name": p.get("tollplaza_name"),
            "state": state,
            "nh_no": nh_norm,
            "lat": lat,
            "lon": lon,
            "location": p.get("location"),
            "chainage": p.get("chainage"),
            "project_lanes": p.get("project_lanes"),
            "contractor_name": p.get("contractor_name"),
            "helpline_patrol": p.get("helpline_patrol"),
            "helpline_ambulance": p.get("helpline_ambulance"),
            "helpline_crane": p.get("helpline_crane"),
            "nearest_police_station": p.get("nearest_police_station"),
            "police_station_contact": p.get("police_station_contact"),
            "nearest_hospitals": p.get("nearest_hospitals"),
            "active": bool(p.get("active", True)),
        })
    return cleaned


def build_fastag_corridors(plazas, target_states=("TAMIL NADU", "KERALA", "MAHARASHTRA")):
    by_nh = defaultdict(list)
    for p in plazas:
        if p["nh_no"] and p["active"]:
            if any(s in p["state"].upper() for s in target_states) or (p["nh_no"] == "NH-544" and p["lat"] < 13.5):
                by_nh[p["nh_no"]].append(p)

    corridors = []
    for nh, plist in by_nh.items():
        if len(plist) < 2:
            continue
        plist.sort(key=lambda x: (x["lon"], x["lat"]))
        for a, b in zip(plist[:-1], plist[1:]):
            straight_km = haversine_m(a["lat"], a["lon"], b["lat"], b["lon"]) / 1000.0
            if 10.0 <= straight_km <= 95.0:
                road_km = round(straight_km * 1.12, 1)
                corridors.append({
                    "corridor_id": f"FASTAG-{nh}-{a['tollplaza_id']}-{b['tollplaza_id']}",
                    "nh_no": nh,
                    "state": a["state"] or b["state"],
                    "plaza_a": a["name"],
                    "plaza_b": b["name"],
                    "plaza_a_coords": [a["lat"], a["lon"]],
                    "plaza_b_coords": [b["lat"], b["lon"]],
                    "estimated_road_km": road_km,
                    "min_legal_time_min_at_80kmh": round((road_km / 80.0) * 60.0, 1),
                    "min_legal_time_min_at_100kmh": round((road_km / 100.0) * 60.0, 1),
                    "hardware_cost_lakhs": 0.0,
                    "enforcement_method": "Zero-hardware FASTag entry/exit timestamp average-speed check",
                })
    return corridors


def extract_nh544_speed_shock(plazas):
    osm = json.loads((RAW / "nh544_and_rural_feeders.json").read_text(encoding="utf-8"))
    elements = osm.get("elements", [])
    nh_ways = [e for e in elements if len(e.get("geometry", [])) >= 2 and e.get("tags", {}).get("highway") == "trunk"]
    rural_ways = [e for e in elements if len(e.get("geometry", [])) >= 2 and e.get("tags", {}).get("highway") != "trunk"]

    nh544_tagged = [w for w in nh_ways if any(k in str(w.get("tags", {}).get("ref", "")).upper() for k in ("544", "47"))]
    selected_nh = nh544_tagged if len(nh544_tagged) >= 40 else nh_ways

    rural_grid = defaultdict(list)
    for rw in rural_ways:
        rtype = rw.get("tags", {}).get("highway", "rural")
        rname = rw.get("tags", {}).get("name") or f"Unnamed {rtype} road"
        rid = rw.get("id")
        for pt in rw["geometry"]:
            rural_grid[(int(pt["lat"] * 1000), int(pt["lon"] * 1000))].append((rid, rtype, rname, pt["lat"], pt["lon"]))

    origin_lat, origin_lon = 10.8430, 76.8440
    end_lat, end_lon = 11.2090, 77.4480
    vec_lat, vec_lon = end_lat - origin_lat, end_lon - origin_lon
    vec_len2 = vec_lat ** 2 + vec_lon ** 2
    corridor_span_km = haversine_m(origin_lat, origin_lon, end_lat, end_lon) / 1000.0

    bins = defaultdict(lambda: {
        "lats": [], "lons": [], "curve_angles": [],
        "lit_yes": 0, "lit_no": 0, "lit_unknown": 0,
        "maxspeeds": [], "lanes": [], "feeders": {},
    })

    for w in selected_nh:
        tags = w.get("tags", {})
        geom = w["geometry"]
        lit = str(tags.get("lit", "")).lower()
        maxspeed, lanes = tags.get("maxspeed"), tags.get("lanes")

        bearings = []
        for i in range(len(geom) - 1):
            p1, p2 = geom[i], geom[i + 1]
            if haversine_m(p1["lat"], p1["lon"], p2["lat"], p2["lon"]) >= 5.0:
                bearings.append((i, bearing_deg(p1["lat"], p1["lon"], p2["lat"], p2["lon"])))

        deflection_at = {
            bearings[j][0]: angle_diff_deg(bearings[j - 1][1], bearings[j][1])
            for j in range(1, len(bearings))
        }

        for i, pt in enumerate(geom):
            lat, lon = pt["lat"], pt["lon"]
            proj = ((lat - origin_lat) * vec_lat + (lon - origin_lon) * vec_lon) / vec_len2
            if proj < -0.05 or proj > 1.05:
                continue
            bin_km = round(max(0.0, proj * corridor_span_km) * 2.0) / 2.0
            b = bins[bin_km]
            b["lats"].append(lat)
            b["lons"].append(lon)
            b["curve_angles"].append(deflection_at.get(i, 0.0))
            if lit == "yes":
                b["lit_yes"] += 1
            elif lit == "no":
                b["lit_no"] += 1
            else:
                b["lit_unknown"] += 1
            if maxspeed and re.search(r"\d+", str(maxspeed)):
                b["maxspeeds"].append(int(re.search(r"\d+", str(maxspeed)).group(0)))
            if lanes and re.search(r"\d+", str(lanes)):
                b["lanes"].append(int(re.search(r"\d+", str(lanes)).group(0)))

            gx, gy = int(lat * 1000), int(lon * 1000)
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    for rid, rtype, rname, rlat, rlon in rural_grid.get((gx + dx, gy + dy), ()):
                        if rid not in b["feeders"] and haversine_m(lat, lon, rlat, rlon) <= 65.0:
                            b["feeders"][rid] = (rtype, rname)

    south_plazas = [p for p in plazas if 8.0 <= p["lat"] <= 14.0 and 74.5 <= p["lon"] <= 81.0]
    ordered_kms = sorted(bins.keys())

    raw_rows = []
    for idx, km in enumerate(ordered_kms):
        b = bins[km]
        lat, lon = float(np.mean(b["lats"])), float(np.mean(b["lons"]))
        max_curve = float(max(b["curve_angles"])) if b["curve_angles"] else 0.0
        sum_curve = float(sum(a for a in b["curve_angles"] if a >= 2.5))
        feeder_count = len(b["feeders"])

        prev_curves = [
            max(bins[k_prev]["curve_angles"]) if bins[k_prev]["curve_angles"] else 0.0
            for k_prev in ordered_kms[max(0, idx - 3):idx]
        ]
        approach_straightness = 1.0 - min(1.0, (np.mean(prev_curves) if prev_curves else 0.0) / 15.0)
        raw_curve_shock = (max_curve * 1.8 + sum_curve * 0.45) * (0.5 + 0.5 * approach_straightness)

        if b["lit_yes"] > 0:
            lighting_status = "lit_verified"
        elif b["lit_no"] > 0:
            lighting_status = "unlit_verified"
        else:
            lighting_status = "lighting_unverified_osm"

        nearest_plaza = min(south_plazas, key=lambda p: haversine_m(lat, lon, p["lat"], p["lon"]))
        plaza_dist_km = round(haversine_m(lat, lon, nearest_plaza["lat"], nearest_plaza["lon"]) / 1000.0, 1)

        raw_rows.append({
            "segment_id": f"NH544-KM-{km:05.1f}",
            "nh_no": "NH-544",
            "corridor": "Chengapally-Coimbatore-Walayar (TN)",
            "km_bin_500m": km,
            "lat": round(lat, 6),
            "lon": round(lon, 6),
            "design_speed_kmh": int(np.median(b["maxspeeds"])) if b["maxspeeds"] else 80,
            "lanes": int(np.median(b["lanes"])) if b["lanes"] else 4,
            "max_curve_deg": round(max_curve, 1),
            "total_curve_deflection_deg": round(sum_curve, 1),
            "approach_straightness": round(approach_straightness, 2),
            "raw_curve_shock": raw_curve_shock,
            "rural_feeder_count": feeder_count,
            "rural_feeder_types": ",".join(sorted({t for t, _ in b["feeders"].values()})),
            "lighting_status": lighting_status,
            "is_unlit_or_unverified": int(lighting_status != "lit_verified"),
            "corridor_monotony_score": round(min(100.0, approach_straightness * 70.0 + (25.0 if max_curve < 3.0 and feeder_count <= 1 else 0.0)), 1),
            "nearest_toll_plaza": nearest_plaza["name"],
            "nearest_toll_dist_km": plaza_dist_km,
            "helpline_patrol": nearest_plaza["helpline_patrol"],
            "helpline_ambulance": nearest_plaza["helpline_ambulance"],
            "nearest_police_station": nearest_plaza["nearest_police_station"],
            "nearest_hospitals": nearest_plaza["nearest_hospitals"],
            "contractor_name": nearest_plaza["contractor_name"],
        })

    seg_df = pd.DataFrame(raw_rows)
    c95 = max(1.0, float(np.percentile(seg_df["raw_curve_shock"], 95)))
    f95 = max(1.0, float(np.percentile(seg_df["rural_feeder_count"], 95)))
    seg_df["curve_surprise_index"] = (seg_df["raw_curve_shock"] / c95 * 100.0).clip(0, 100).round(1)
    seg_df["feeder_conflict_index"] = (seg_df["rural_feeder_count"] / f95 * 100.0).clip(0, 100).round(1)
    interaction_bonus = ((seg_df["curve_surprise_index"] * seg_df["feeder_conflict_index"]) / 100.0) * 0.20
    seg_df["speed_shock_score"] = (
        0.48 * seg_df["curve_surprise_index"]
        + 0.42 * seg_df["feeder_conflict_index"]
        + interaction_bonus
    ).clip(0, 100).round(1)
    seg_df = seg_df.drop(columns=["raw_curve_shock"])

    seg_df.to_csv(PROCESSED / "nh544_segments_geometry.csv", index=False)
    print(f"Updated NH-544 Geometry: {len(seg_df)} segments | High Speed-Shock (>=65): {(seg_df['speed_shock_score'] >= 65).sum()} | Medium (40-64): {((seg_df['speed_shock_score'] >= 40) & (seg_df['speed_shock_score'] < 65)).sum()}")
    return seg_df


if __name__ == "__main__":
    plazas = parse_toll_plazas()
    corridors = build_fastag_corridors(plazas)
    (PROCESSED / "fastag_corridors.json").write_text(json.dumps(corridors, indent=2), encoding="utf-8")
    nh544_c = [c for c in corridors if c["nh_no"] == "NH-544"]
    print(f"NH-544 (TN/KL) FASTag Corridors: {len(nh544_c)}")
    for c in nh544_c:
        print("  ", c["plaza_a"], "->", c["plaza_b"], f"| {c['estimated_road_km']} km | min {c['min_legal_time_min_at_80kmh']} min @ 80 km/h")
    extract_nh544_speed_shock(plazas)
