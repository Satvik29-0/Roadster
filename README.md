# ROADSTER — Rural Crash Intelligence & Driver Co-Pilot
**Powered by RoadPulse AI (`v2.2-wsp-calibrated` + 4-Tier Industry MLOps Drift Guard)**

> **Core Engineering Principle:** Feeding raw accident CSVs straight into an LLM produces generic boilerplate (*"add signs, reduce speed, enforce rules"*). A defensible, real-world system splits the job into **two distinct engines**:
> 1. **Statistical Diagnosis Engine** — identifies which specific, compounding factors actually drive crash severity at each location (`Empirical Bayes` + `5-Member Hybrid Ensemble` + `TreeSHAP`).
> 2. **Evidence-Grounded Prescription Engine** — maps diagnosed patterns to proven engineering interventions, empirical Crash Modification Factors (`CMF`), official `IRC` design standards, and `0/1 Knapsack` ₹ budget optimization.

---

## Why This Matters: The Widening Rural Lethality Gap

- **2024 Baseline (MoRTH)**: **70.8%** of road deaths occurred in rural areas, **~70%** of crashes involved over-speeding, and National Highways accounted for **36.6%** of all fatalities on **31%** of crashes (**150,958** NH accidents and **64,772** NH fatalities nationwide; Tamil Nadu #1 in NH accidents at **20,672** and #2 in NH deaths at **6,376**).
- **2025 Escalation (MoRTH *Road Accidents in India 2025*, released Dec 2026)**: Rural areas rose further to **71.5%** of fatalities (**1,32,085** rural deaths), with rural crash severity at **41.7 deaths per 100 accidents**—nearly **48% higher** than urban roads (**28.2**). The lethality gap is widening.

---

## Whole System Architecture (Core Model + Dual-Mode App)

ROADSTER combines an offline deterministic geospatial/ML pipeline (`model/src/01`–`04`), a 22-endpoint FastAPI + SQLite + 4-Tier MLOps Drift Guard server (`05_live_api.py`), and a Dual-Mode Flutter application (`roadster_app/`) that runs both **live against FastAPI** and **100% offline** via bundled JSON assets and a mirrored Dart engine.

```mermaid
flowchart TD
    subgraph Data["1. Existing Indian Data & Geometry (₹0 New Roadside Hardware)"]
        Z["NHAI Zenodo Crash Logs (8,116 raw -> 4,053 deduplicated)"]
        OSM["OpenStreetMap NH-544 Vector Geometry (164 x 500m, 1,840 feeders)"]
        GS["PM GatiShakti GeoParquet (10,317 NHs across 33+ States/UTs)"]
        FT["FASTag Plaza Network (1,671 plazas, 101 corridors / 38 NHs)"]
        WX["Open-Meteo Live Weather + MoRTH 2024 Benchmarks"]
    end

    subgraph CoreML["2. RoadPulse AI v2.2 Core Model Pipeline (Python 01-04)"]
        M1["01_preprocess.py\nExact deduplication & 2022/2023 leakage isolation"]
        M2["02_speed_shock_geometry.py\nCurve Surprise, Speed-Shock & Feeder Extraction"]
        M3["03_train_stretch_ranker.py\n5-Member Hybrid Ensemble (LGBM, HGB, ET, LR, 361-param MLP)\n+ 13 Highway-Agnostic Empirical Bayes Features"]
        M4["04_diagnose_and_optimize.py\nTreeSHAP + Fatal Floor (>=72) + IRC Guardrails + 0/1 Knapsack"]
        M1 --> M2 --> M3 --> M4
    end

    subgraph LiveRuntime["3. Live 3-Speed FastAPI + MLOps Sidecar (Port 8000)"]
        API["05_live_api.py (22 OpenAPI Endpoints)"]
        SQL["SQLite (roadpulse_live.db)\nHaversine Snapping & EB Posterior Rescoring (<200ms)"]
        WSP["weight_space_editor.py\n0.025-0.113 ms Rank-1 MLP Policy Patches + 1-Click Rollback"]
        DG["drift_guard.py\n4-Tier MLOps Drift Guard (PSI, CBPE, CURE, HSM Cx, LGBM Refit)"]
        RB["region_brief_builder.py\nMoRTH Blackspot Meter, PD <=₹25L Sanction & BOQ HTML"]
        API <--> SQL
        API <--> WSP
        API <--> DG
        API <--> RB
    end

    subgraph FlutterApp["4. ROADSTER Flutter App (roadster_app/)"]
        REPO["RoadpulseRepository\nLive HTTP (2.5s timeout) + Offline Dart Engine (Knapsack, CMF, Guardrails)"]
        STATE["RoadsterState (ChangeNotifier)"]
        OFF["Officer Mode (5 Tabs)\nHome · Map · Analysis (MLOps v2.2) · Simulate · Reports"]
        DRV["Driver Co-Pilot Mode\nFull-Bleed Live Map · 500m Geofences · Overspeed HUD · flutter_tts Voice"]
        REPO <--> STATE
        STATE --> OFF
        STATE --> DRV
    end

    Data --> CoreML
    CoreML --> LiveRuntime
    LiveRuntime <-->|"REST JSON"| REPO
    CoreML -.->|"Bundled JSON Assets (Offline Fallback)"| REPO
```

---

## End-to-End 5-Stage Methodology

```mermaid
flowchart LR
    S1["1. Ingest, Normalize & Cluster\n(eDAR + 500m MoRTH / IRC:131-2022)"]
    S2["2. Diagnose Root Causes\n(Hybrid ML + TreeSHAP)"]
    S3["3. Map to Countermeasures\n(Deterministic Rule Matrix + IRC)"]
    S4["4. Score Impact & Trade-Offs\n(CMF + 0/1 Knapsack ₹)"]
    S5["5. Audit Briefs & Feedback\n(Work Orders + MLOps Drift Guard)"]
    S1 --> S2 --> S3 --> S4 --> S5
```

1. **Ingest, Normalize & Cluster Blackspots (Spatial Grounding Before ML)**: Standardizes historical crash logs into an India **eDAR** compatible schema, removes exact duplicates (`4,063` stripped → `4,053` unique crashes), isolates cross-highway temporal shifts, and applies both the **MoRTH 500 m rule** (`≥ 5` fatal/grievous crashes or `≥ 10` fatalities in 3 years) and **IRC:131-2022** corridor Severity Index clustering.
2. **Diagnose Root Causes & Compounding Risk Factors (Tabular ML + TreeSHAP)**: Trains the 5-member hybrid ensemble (`ExtraTrees 30%` + `WSP MLP 30%` + `LogisticRegression 18%` + `LightGBM 12%` + `HistGradientBoosting 10%`) on **13 highway-agnostic Empirical Bayes features**, enforces a **Fatal Severity Floor (`≥ 72.0` if `hist_fatal ≥ 1`)**, and explains every stretch via **TreeSHAP**.
3. **Map Diagnosed Factors to Verified Countermeasures (Deterministic Guardrails + IRC)**: Passes SHAP signatures through a deterministic rule matrix grounded in **IRC:131-2022**, **IRC:67-2022**, **IRC:35-2015**, **IRC:99-2018**, **IRC:79**, **IRC:119-2015**, **IRC:SP:84**, **IRC:SP:88-2019**, and **iRAP**. Hard-blocks illegal NH mainline speed breakers on `≥ 60 km/h` highways (`60` blocked) and redirects to `300m–200m–100m` village slowdown zones.
4. **Score Impact, Cost Tier & Countermeasure Trade-Offs (CMF + 0/1 Knapsack)**: Attaches **FHWA CMF Clearinghouse** effectiveness (compound CMF floored at `0.35`), cost tier, deployment window (`7–21` days), and interaction warnings, then solves exact **0/1 Knapsack** allocation for district budgets (`₹25L`, `₹50L`, `₹100L`).
5. **Generate Audit-Ready Briefs, Driver Co-Pilot Alerts & Feedback Loop**: Produces itemized NHAI work orders, **Honesty Cards** with field-audit checklists, **4-Tier MLOps Drift Guard** telemetry, and live **Driver Co-Pilot** geofenced **Voice Alerts**.

---

## Complete Feature Inventory (Every Implemented Feature)

### A. Officer Mode (5-Tab Engineering & Decision Dashboard)

1. **Home Dashboard (`home_screen.dart`)**
   - Custom **ROADSTER** branding & logo (`assets/images/roadster_logo.jpg`), time-aware Officer greeting, and one-tap **`Driver`** mode switcher pill.
   - Interactive **Highway Scope Picker** (`NH-544 | Tamil Nadu`, `All-India FASTag | 38 NHs`, `Maharashtra`, `Kerala`) displaying MoRTH 2024 All-India NH totals (`150,958` accidents, `64,772` deaths).
   - **4-Column Pastel KPI Grid**: `Critical Locations`, `Village Merges`, `Dark Stretches`, and `Weather Alerts`.
   - **Corridor Intelligence Hero Card** highlighting the peak blackspot with direct `Open Map →` navigation.
   - **2×2 Quick Actions Grid** (`Risk Analysis`, `Intervention Studio`, `Safety Simulator`, `Work Orders`).
   - **Active Alerts** card showing live Open-Meteo weather/night risk multipliers (`1.15×` / `1.22×`) and priority patrol/ambulance modal.
   - **Engine Status & Server Config Sheet**: Shows **LIVE API** vs **OFFLINE ENGINE** status, model version, active WSP patches, and editable FastAPI URL.

2. **All-India & Multi-Corridor Map (`corridor_map_screen.dart`)**
   - **High-Fatal Critical Default View**: Plots `CRITICAL` segments with `≥ 2` historical deaths with death counts printed directly on red map pins.
   - **Quick-Jump Corridor Chips**: `All 3 Corridors`, `NH-544 (TN)`, `NH-65 (Pune–Solapur)`, and `NH-19 (Barwa-Adda–Panagarh)` covering **443 scored segments across 4 states**.
   - **All-India Highways (`10,317` segments)**: PM GatiShakti National Highway polyline layer with a **`Filter by State / UT`** dropdown across 33+ Indian States & UTs.
   - Additional tier chips (`All Critical`, `High`, `All`), `+` / `-` zoom buttons, and interactive **Segment Bottom Sheets** linking to the full Intervention Studio.

3. **Risk Analysis, Audit & MLOps v2.2 (`risk_analysis_screen.dart`)**
   - **Hotspots Ranker**: Searchable by `segment_id` or toll plaza, filterable by `High-Fatal Critical`, `CRITICAL`, `HIGH`, `ALL`, sorted by `Deaths` then `Risk`, with `FATAL FLOOR` badges.
   - **Model & Audit**: Displays 100% IRC Guardrail compliance (`60` blocked), Unseen-Future Ensemble benchmarks (`N = 279`), and the **Rule-02 Failure-Mode Slice Audit** (Clear vs Wet vs Night).
   - **MLOps v2.2 (4-Tier Industry Drift Guard)**:
     - *Tier 1*: Schema & Data-Quality Gate, SHAP-Weighted PSI (`1.92`), KS 2-sample, Adversarial AUC (`0.9973`), Label-Free CBPE AUC (`0.7642`), and top drifted features.
     - *Tier 2*: Custom-painted **AASHTO HSM CURE Plot** (`±2σ` Hauer–Bamfo bands, `98.3%` outside `±2σ`, `STRUCTURAL_CORRIDOR_SHIFT`).
     - *Tier 3 & 4*: HSM Local Calibration Factor (`Cx = 0.6868` in `0.06 ms`), immutable LightGBM leaf refit (`22.64 ms`, holdout AUC `0.9076 → 0.9160`, Brier `0.1263 → 0.1170`), 2-window hysteresis (`2/2`), Shadow Gate (`PROMOTE_CHALLENGER_LEAF_REFIT` / `KEEP_FROZEN_CHAMPION` on stress test), SHA-256 lineage log, and interactive **Run Tier-3/4 MLOps Adaptation** button.
   - **Region Briefs**: Tamil Nadu MoRTH 2024 context + 4 local Toll-Belt Briefs.

4. **Safety Simulator (`safety_simulator_screen.dart`)**
   - **Weight-Space Programming (WSP)**: Zero-retraining rank-1 neural weight edits (`Monsoon Night`, `Fatigue Truck`, `Feeder Surge`) with Alpha slider (`0.1–1.2`), `0.025–0.113 ms` latency readout, and **1-Click Rollback**.
   - **What-If & IRC Guardrail Sandbox**: Select any segment, toggle IRC interventions (including `UNSAFE_MAINLINE_BREAKER` to watch IRC:99-2018 block it and auto-substitute `IRC_SP84_FEEDER_PKG` + `IRC_99_RUMBLE`), and view real-time compound CMF & risk drop.
   - **Smart ₹ Budget Planner (0/1 Knapsack)**: Interactive slider (`₹10L–₹200L`, presets `₹25L`, `₹50L`, `₹100L`) comparing RoadPulse Knapsack vs Naive crash-count spend (`+132.2%` at ₹25L).
   - **Zero-Hardware FASTag Speed Check**: Plaza-to-plaza average speed calculator (`80` / `100 km/h` limits) and e-challan alert generator.
   - **Live Police e-DAR Incident Simulator**: Submits live incidents (`< 200 ms`) with SQLite persistence & Bayesian posterior re-scoring.

5. **NHAI Work Orders, Segment Detail & Custom CSV (`reports_screen.dart`, `segment_detail_screen.dart`)**
   - **NHAI Work Orders**: Filterable by `PD Direct ≤ ₹25L` (Circular `12.25/2022` & `12.33/2023`) vs `All Critical & High`.
   - **Segment Deep-Dive**: Composite Risk + ML Prob, Speed-Shock & Curve Surprise scores, TreeSHAP driver bars, itemized IRC BOQ (`7–21` days), blocked guardrails, **300m–200m–100m Village Slowdown Plan**, **Honesty Card** caveats, and nearest toll/patrol helpline.
   - **Custom Corridor CSV Scorer**: Paste any Indian highway's e-DAR CSV (`lat, lon, severity, hour, weather, vehicle_type`) to score 500m blocks and generate a Knapsack plan.

### B. Driver Co-Pilot Mode (`driver_mode_screen.dart`, `driver_telemetry_service.dart`, `driver_voice_service.dart`)
- **Dedicated Dark-Cockpit Navigation Map**: Full-bleed `flutter_map` with NH-544 polyline, High-Fatal Critical pins (showing death counts), **`500 m` red geofence halos**, and a moving driver vehicle pin with live speed tag.
- **Real-Time Map Alert Overlays**: Floating **OVERSPEEDING** (`+X km/h` above segment `designSpeedKmh`) and **HIGH-FATAL ZONE** (`approaching ≤ 1,500 m` / `inside ≤ 500 m`) banners directly over the map.
- **Spoken Voice Alerts (`flutter_tts`)**: Speaks overspeed warnings (`15s` cooldown) and High-Fatal Zone warnings (deduplicated per segment/state) in `en-IN`, with a **`Voice On` / `Muted`** toggle.
- **Floating Speedometer & Controls**: Oversized digital speed readout + circular Indian speed-limit sign, `+` / `-` / re-center buttons, and **NH-544 Drive & Speed Simulator** (`Simulate Drive`, `Jump to Fatal Zone`, speed slider `30–130 km/h`).

---

## Example Diagnosed Blackspot Output

```json
{
  "cluster_id": "NH-CORRIDOR-SEG-042",
  "window": "2023-2025 (500 m stretch, 14 crashes, 7 fatal)",
  "diagnosed_signature": {
    "dominant_crash_type": "Nighttime single-vehicle run-off-road + head-on",
    "top_shap_drivers": [
      { "feature": "light_condition = Unlit Darkness", "impact": "+0.41 log-odds fatal" },
      { "feature": "geometry = Sharp Horizontal Curve", "impact": "+0.29 log-odds fatal" },
      { "feature": "hour_bucket = 23:00-04:00 (fatigue window)", "impact": "+0.22 log-odds fatal" }
    ],
    "data_caveat": "No AADT exposure count provided; ranked by crash severity & count."
  },
  "recommended_bundle": [
    {
      "priority": 1,
      "tier": "Quick Win (Low Cost, Weeks)",
      "pillar": "Signage & Night Visibility",
      "action": "Curve chevron boards (ASTM D4956 Type IV/XI sheeting) + widened 6-inch edge lines",
      "standards": ["IRC:67-2022", "IRC:79", "IRC:35-2015"],
      "evidence": "Chevrons: ~25% nighttime crash cut (CMF ID 2439); wider edge lines: ~37% fatal/injury cut (CMF ID 4737)"
    },
    {
      "priority": 2,
      "tier": "Quick Win (Low Cost, Weeks)",
      "pillar": "Speed Management / Fatigue",
      "action": "Shoulder rumble strips + dynamic advisory speed sign (avoid standalone centerline strips on tight radius without shoulder recovery)",
      "standards": ["IRC:99-2018", "IRC:131-2022"],
      "evidence": "Shoulder rumble strips: 13%-51% run-off-road fatal/injury cut (CMF IDs 3425, 3648)"
    },
    {
      "priority": 3,
      "tier": "Capital Upgrade (Medium Cost, Months)",
      "pillar": "Night Visibility & Forgiving Roadside",
      "action": "Curve lighting + continuous W-beam barrier shielding culvert headwalls",
      "standards": ["IRC:SP:88-2019", "IRC:131-2022"],
      "evidence": "Rural highway lighting: ~28% nighttime injury cut (CMF ID 192)"
    }
  ],
  "field_audit_verify": [
    "Check vegetation blocking existing sign sightlines",
    "Measure posted speed vs. 85th-percentile approach speed and curve banking",
    "Inspect unshielded culvert ends/utility poles in roadside clear zone"
  ]
}
```

---

## Core Cause → Countermeasure Mapping Matrix

| Diagnosed Accident Pattern | Theme Pillar | Priority Low-Cost / Engineering Fixes | Key IRC Reference | Documented Effect (FHWA CMF) |
|---|---|---|---|---|
| **Village / junction approach overspeeding** | Speed Management | Gateway transition markings, optical speed bars, step-down speed limits, speed humps/tables only on lower-speed minor approaches | `IRC:99-2018`, `IRC:35-2015` | Transverse rumble strips alone yield modest effect (`~1.3%` drop, CMF `0.987`); combine with visual/physical narrowing |
| **Head-on / lane-drift overtaking** | Road Design & Fatigue | Centerline rumble strips (on straight/wide stretches), widened edge lines (`4→6 in.`), designated overtaking zones | `IRC:35-2015`, `IRC:131-2022` | Centerline strips: **44%–64%** head-on/sideswipe fatal & injury drop; wider edge lines: **37%** fatal & injury drop |
| **Corridor-wide chronic overspeeding** | Low-Cost Enforcement | Solar radar speed feedback signs, rotating mobile interceptors, point-to-point average speed corridors, fleet GPS telemetry | `IRC:67-2022` | Automated speed enforcement and corridor feedback reduce excessive speeding far more consistently than lone static signs |
| **Night curve run-off-road** | Signage & Night Visibility | High-intensity microprismatic chevron boards (ASTM D4956 Type IV/VIII/IX/XI), retroreflective road studs, delineators | `IRC:67-2022`, `IRC:79` | Chevrons: **16%** overall & **25%** nighttime fatal/injury crash reduction |
| **Night pedestrian / village-crossing strikes** | Night Visibility & VRU Design | Targeted intersection lighting, pedestrian refuge islands, high-visibility crossings, reflective tape on slow/farm vehicles | `IRC:35-2015`, `IRC:131-2022` | Rural highway lighting: **28%** nighttime injury drop; intersection lighting: **42%** ped injury & **78%** fatal ped drop |
| **Fatal rollover / rigid-object strike** | Forgiving Roadsides & Post-Crash | Clear rigid objects/trees, continuous W-beam crash barriers (matched containment class), QR/km trauma markers & rest bays | `IRC:SP:88-2019`, `IRC:131-2022` | Converts lethal energy impacts into redirectable crashes and shrinks emergency-response delay |

---

## Live FastAPI Surface (22 OpenAPI Endpoints)

| Group | Endpoints |
|---|---|
| **Core & Diagnostics (6)** | `GET /health`, `GET /metrics`, `GET /hotspots`, `GET /hotspots/{segment_id}`, `POST /what-if`, `POST /budget/optimize` |
| **Live Ingestion & Enforcement (5)** | `POST /ingest/incident`, `POST /ingest/edar`, `POST /corridor/ingest-edar-csv`, `GET /weather/live-alerts`, `POST /enforcement/fastag-check` |
| **Briefs & Work Orders (4)** | `GET /briefs/regions`, `GET /briefs/road/{nh_no}`, `GET /work-order/{segment_id}`, `GET /work-order/{segment_id}/report` |
| **WSP & Drift (3)** | `POST /wsp/patch`, `POST /wsp/rollback`, `GET /drift/status` |
| **4-Tier MLOps Drift Guard (4)** | `GET /mlops/drift/full-audit`, `GET /mlops/cure-plot`, `POST /mlops/adapt/run`, `GET /mlops/lineage` |

---

## Quick Start & Verification

### 1. Run the Flutter App (`roadster_app/`)
```powershell
cd roadster_app
flutter pub get
flutter run -d chrome
```
Run static analysis & automated tests (`0` lint issues, `5/5` tests passing):
```powershell
cd roadster_app
flutter analyze
flutter test
```

### 2. *(Optional)* Run the Live FastAPI Backend
```powershell
pip install -r requirements.txt
python -m uvicorn model.src.05_live_api:app --port 8000
```

---

## Project Documents & Demo

- **Full Product Requirements Document (PRD)**: [PRD_ROADSTER.md](PRD_ROADSTER.md)
- **120-Second Demo & Pitch Video**: [brag-output-2026-12-26-225248/brag.mp4](brag-output-2026-12-26-225248/brag.mp4)
