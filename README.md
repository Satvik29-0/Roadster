# ROADSTER — Rural Crash Intelligence & Driver Co-Pilot
**Powered by RoadPulse AI (`v2.2-wsp-calibrated` + 4-Tier Industry MLOps Drift Guard)**

> **Core Engineering Principle:** Feeding raw accident CSVs straight into an LLM produces generic boilerplate (*"add signs, reduce speed, enforce rules"*). A defensible, real-world system splits the job into **two distinct engines**:
> 1. **Statistical Diagnosis Engine** — identifies which specific, compounding factors actually drive crash severity at each location (`Empirical Bayes` + `5-Member Hybrid Ensemble` + `TreeSHAP`).
> 2. **Evidence-Grounded Prescription Engine** — maps diagnosed patterns to proven engineering interventions, empirical Crash Modification Factors (`CMF`), official `IRC` design standards, and `0/1 Knapsack` ₹ budget optimization.

---

## 1. Theme and Problem

**Theme:** Theme 1 — Safer Speeds on Rural Roads & Highways (IIT Madras CoERS Road Safety Hackathon 2027)

India's rural and National Highway network faces a widening lethality crisis:
- **MoRTH 2024 Baseline**: **70.8%** of all road deaths occurred in rural areas, **~70%** of crashes involved over-speeding, and National Highways accounted for **36.6%** of all fatalities on **31%** of crashes (**150,958** NH accidents and **64,772** NH fatalities nationwide; Tamil Nadu ranked **#1** in NH accidents at **20,672** and **#2** in NH deaths at **6,376**).
- **MoRTH 2025 Escalation (*Road Accidents in India 2025*, released Dec 2026)**: Rural areas rose further to **71.5%** of fatalities (**1,32,085** rural deaths), with rural crash severity reaching **41.7 deaths per 100 accidents**—nearly **48% higher** than urban roads (**28.2**).
- **Operational Bottleneck**: Authorities wait until a 500 m stretch suffers **5 severe crashes or 10 deaths over 3 years** before declaring an official blackspot. District offices lack ₹-crore budgets for roadside radar/CCTV poles everywhere, and ad-hoc speed breakers on `≥ 60 km/h` NH mainlines create lethal launch hazards.

---

## 2. Solution Overview

**ROADSTER** is a **zero-hardware** Rural Crash Intelligence platform (Flutter Mobile/Web App + 22-endpoint FastAPI + RoadPulse AI v2.2) that turns India's existing highway data into proactive engineering action and real-time driver protection:

- **Dual-Mode Architecture**: Works **live** against the FastAPI + SQLite server and **100% offline** via bundled JSON assets and an exact Dart mirror of the 0/1 Knapsack, CMF, and IRC Guardrail engines.
- **Officer Mode (5-Tab Engineering Suite)**:
  - **Home**: Scope picker (`NH-544`, `All-India FASTag`, `Maharashtra`, `Kerala`), 4 KPI cards, Corridor Intelligence hero card, Live Open-Meteo Weather Alerts, Server Status sheet.
  - **Map**: Defaults to **High-Fatal Critical** (`CRITICAL` + `≥ 2` deaths) with death counts on pins; quick-jump chips across **443 scored segments in 4 states** (`NH-544` TN, `NH-65` MH, `NH-19` JH–WB) plus **10,317 PM GatiShakti Indian highways** filterable across 33+ States & UTs.
  - **Analysis**: Searchable segment ranker, Unseen-Future Ensemble & Rule-02 Failure Audit, 100% IRC Guardrail Audit, **MLOps v2.2 (4-Tier Drift Guard)** with AASHTO HSM CURE plot, and MoRTH 2024 Region/Toll-Belt Briefs.
  - **Simulate**: **Weight-Space Programming (WSP)** (`0.025–0.113 ms` zero-retraining neural patches + 1-click rollback), **What-If IRC Guardrail Sandbox**, exact **0/1 Knapsack ₹ Budget Planner**, **FASTag** plaza-to-plaza speed check, and `< 200 ms` **e-DAR** live incident simulator.
  - **Reports & Segment Deep-Dive**: NHAI Project Director (`≤ ₹25L`) work orders with itemized IRC BOQs, 300m–200m–100m village slowdown plans, Honesty Cards, and custom highway e-DAR CSV scoring.
- **Driver Co-Pilot Mode**:
  - Dedicated dark-cockpit full-bleed navigation map with `500 m` red geofence halos around High-Fatal Zones, live **OVERSPEEDING** & **HIGH-FATAL ZONE** map overlays, spoken **Voice Alerts** (`flutter_tts` in `en-IN` with cooldowns & mute toggle), oversized speedometer + circular Indian speed-limit sign, and an **NH-544 Drive & Speed Simulator**.
- **Novelty & USPs**:
  - **₹0 New Roadside Hardware** (uses Zenodo, OSM, PM GatiShakti, FASTag, Open-Meteo).
  - **Weight-Space Programming (WSP)** on a 361-param tabular MLP head (`0.025–0.113 ms` rank-one updates with 1-click rollback).
  - **4-Tier MLOps Drift Guard Sidecar** (`CBPE`, `AASHTO HSM CURE ±2σ`, `HSM Cx`, `< 20 ms` LightGBM leaf refit, 2-window hysteresis, SHA-256 lineage).

---

## 3. How It Works

### Whole System Architecture (Core Model + Dual-Mode App)

```mermaid
flowchart TD
    subgraph Data["1. Existing Indian Data & Geometry (₹0 Hardware)"]
        Z["NHAI Zenodo Crash Logs (8,116 raw -> 4,053 unique)"]
        OSM["OpenStreetMap NH-544 Geometry (164 x 500m, 1,840 feeders)"]
        GS["PM GatiShakti GeoParquet (10,317 NHs across 33+ States/UTs)"]
        FT["FASTag Plaza Network (1,671 plazas, 101 corridors / 38 NHs)"]
        WX["Open-Meteo Live Weather + MoRTH 2024-2025 Benchmarks"]
    end

    subgraph CoreML["2. RoadPulse AI v2.2 Core Pipeline (Python 01-04)"]
        M1["01_preprocess.py\nExact deduplication & 2022/2023 leakage isolation"]
        M2["02_speed_shock_geometry.py\nCurve Surprise, Speed-Shock & Feeder Extraction"]
        M3["03_train_stretch_ranker.py\n5-Member Hybrid Ensemble (LGBM, HGB, ET, LR, WSP MLP)"]
        M4["04_diagnose_and_optimize.py\nTreeSHAP + Fatal Floor (>=72) + IRC Guardrails + 0/1 Knapsack"]
        M1 --> M2 --> M3 --> M4
    end

    subgraph LiveRuntime["3. Live FastAPI + MLOps Sidecar (Port 8000)"]
        API["05_live_api.py (22 OpenAPI Endpoints)"]
        SQL["SQLite (roadpulse_live.db) + EB Rescoring (<200ms)"]
        WSP["weight_space_editor.py (0.025-0.113 ms Patches)"]
        DG["drift_guard.py (4-Tier MLOps Drift Guard)"]
        API <--> SQL
        API <--> WSP
        API <--> DG
    end

    subgraph FlutterApp["4. ROADSTER Flutter App (roadster_app/)"]
        REPO["RoadpulseRepository (Live HTTP + Offline Dart Engine)"]
        STATE["RoadsterState (ChangeNotifier)"]
        OFF["Officer Mode (Home · Map · Analysis · Simulate · Reports)"]
        DRV["Driver Co-Pilot HUD (Live Map · 500m Geofences · Voice Alerts)"]
        REPO <--> STATE
        STATE --> OFF
        STATE --> DRV
    end

    Data --> CoreML
    CoreML --> LiveRuntime
    LiveRuntime <-->|"REST JSON"| REPO
    CoreML -.->|"Bundled JSON Assets (Offline Fallback)"| REPO
```

### End-to-End 5-Stage & TRACE Workflow

```mermaid
flowchart LR
    S1["1. Ingest & Cluster\n(eDAR + 500m MoRTH / IRC:131-2022)"]
    S2["2. Diagnose Root Causes\n(Hybrid ML + TreeSHAP)"]
    S3["3. Map Countermeasures\n(Deterministic Matrix + IRC)"]
    S4["4. Score Impact & ₹ ROI\n(FHWA CMF + 0/1 Knapsack)"]
    S5["5. Briefs, Drift & Co-Pilot\n(Work Orders + MLOps + Voice)"]
    S1 --> S2 --> S3 --> S4 --> S5
```

```mermaid
sequenceDiagram
    autonumber
    participant Driver as Driver / Simulator
    participant Geo as DriverTelemetryService
    participant Voice as DriverVoiceService (TTS)
    participant API as FastAPI (05_live_api.py)

    Driver->>Geo: Position + Speed (lat, lon, km/h)
    Geo->>Geo: Haversine scan across 443 segments
    alt speed > designSpeedKmh
        Geo-->>Driver: Red OVERSPEEDING Map Banner
        Geo->>Voice: speakOverspeed() [15s cooldown]
    end
    alt distance <= 500m to Critical (Fatal >= 2)
        Geo-->>Driver: Red 500m Geofence Halo + Banner
        Geo->>Voice: speakFatalZone() [deduplicated]
    end
    API-->>Driver: Live e-DAR (<200ms) & WSP Monsoon Multiplier
```

1. **Ingest, Normalize & Cluster Blackspots (Spatial Grounding Before ML)**: Standardizes historical crash logs into an India **eDAR** compatible schema, removes exact duplicates (`4,063` stripped → `4,053` unique crashes), isolates cross-highway temporal shifts, and applies both the **MoRTH 500 m rule** (`≥ 5` fatal/grievous crashes or `≥ 10` fatalities in 3 years) and **IRC:131-2022** corridor Severity Index clustering.
2. **Diagnose Root Causes & Compounding Risk Factors (Tabular ML + TreeSHAP)**: Trains the 5-member hybrid ensemble (`ExtraTrees 30%` + `WSP MLP 30%` + `LogisticRegression 18%` + `LightGBM 12%` + `HistGradientBoosting 10%`) on **13 highway-agnostic Empirical Bayes features**, enforces a **Fatal Severity Floor (`≥ 72.0` if `hist_fatal ≥ 1`)**, and explains every stretch via **TreeSHAP**.
3. **Map Diagnosed Factors to Verified Countermeasures (Deterministic Guardrails + IRC)**: Passes SHAP signatures through a deterministic rule matrix grounded in **IRC:131-2022**, **IRC:67-2022**, **IRC:35-2015**, **IRC:99-2018**, **IRC:79**, **IRC:119-2015**, **IRC:SP:84**, **IRC:SP:88-2019**, and **iRAP**. Hard-blocks illegal NH mainline speed breakers on `≥ 60 km/h` highways (`60` blocked) and redirects to `300m–200m–100m` village slowdown zones.
4. **Score Impact, Cost Tier & Countermeasure Trade-Offs (CMF + 0/1 Knapsack)**: Attaches **FHWA CMF Clearinghouse** effectiveness (compound CMF floored at `0.35`), cost tier, deployment window (`7–21` days), and interaction warnings, then solves exact **0/1 Knapsack** allocation for district budgets (`₹25L`, `₹50L`, `₹100L`).
5. **Generate Audit-Ready Briefs, Driver Co-Pilot Alerts & Feedback Loop**: Produces itemized NHAI work orders, **Honesty Cards** with field-audit checklists, **4-Tier MLOps Drift Guard** telemetry, and live **Driver Co-Pilot** geofenced **Voice Alerts**.

### Complete Feature Inventory (Every Implemented Feature)

#### A. Officer Mode (5-Tab Engineering & Decision Dashboard)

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

#### B. Driver Co-Pilot Mode (`driver_mode_screen.dart`, `driver_telemetry_service.dart`, `driver_voice_service.dart`)
- **Dedicated Dark-Cockpit Navigation Map**: Full-bleed `flutter_map` with NH-544 polyline, High-Fatal Critical pins (showing death counts), **`500 m` red geofence halos**, and a moving driver vehicle pin with live speed tag.
- **Real-Time Map Alert Overlays**: Floating **OVERSPEEDING** (`+X km/h` above segment `designSpeedKmh`) and **HIGH-FATAL ZONE** (`approaching ≤ 1,500 m` / `inside ≤ 500 m`) banners directly over the map.
- **Spoken Voice Alerts (`flutter_tts`)**: Speaks overspeed warnings (`15s` cooldown) and High-Fatal Zone warnings (deduplicated per segment/state) in `en-IN`, with a **`Voice On` / `Muted`** toggle.
- **Floating Speedometer & Controls**: Oversized digital speed readout + circular Indian speed-limit sign, `+` / `-` / re-center buttons, and **NH-544 Drive & Speed Simulator** (`Simulate Drive`, `Jump to Fatal Zone`, speed slider `30–130 km/h`).

### Example Diagnosed Blackspot Output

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

### Core Cause → Countermeasure Mapping Matrix

| Diagnosed Accident Pattern | Theme Pillar | Priority Low-Cost / Engineering Fixes | Key IRC Reference | Documented Effect (FHWA CMF) |
|---|---|---|---|---|
| **Village / junction approach overspeeding** | Speed Management | Gateway transition markings, optical speed bars, step-down speed limits, speed humps/tables only on lower-speed minor approaches | `IRC:99-2018`, `IRC:35-2015` | Transverse rumble strips alone yield modest effect (`~1.3%` drop, CMF `0.987`); combine with visual/physical narrowing |
| **Head-on / lane-drift overtaking** | Road Design & Fatigue | Centerline rumble strips (on straight/wide stretches), widened edge lines (`4→6 in.`), designated overtaking zones | `IRC:35-2015`, `IRC:131-2022` | Centerline strips: **44%–64%** head-on/sideswipe fatal & injury drop; wider edge lines: **37%** fatal & injury drop |
| **Corridor-wide chronic overspeeding** | Low-Cost Enforcement | Solar radar speed feedback signs, rotating mobile interceptors, point-to-point average speed corridors, fleet GPS telemetry | `IRC:67-2022` | Automated speed enforcement and corridor feedback reduce excessive speeding far more consistently than lone static signs |
| **Night curve run-off-road** | Signage & Night Visibility | High-intensity microprismatic chevron boards (ASTM D4956 Type IV/VIII/IX/XI), retroreflective road studs, delineators | `IRC:67-2022`, `IRC:79` | Chevrons: **16%** overall & **25%** nighttime fatal/injury crash reduction |
| **Night pedestrian / village-crossing strikes** | Night Visibility & VRU Design | Targeted intersection lighting, pedestrian refuge islands, high-visibility crossings, reflective tape on slow/farm vehicles | `IRC:35-2015`, `IRC:131-2022` | Rural highway lighting: **28%** nighttime injury drop; intersection lighting: **42%** ped injury & **78%** fatal ped drop |
| **Fatal rollover / rigid-object strike** | Forgiving Roadsides & Post-Crash | Clear rigid objects/trees, continuous W-beam crash barriers (matched containment class), QR/km trauma markers & rest bays | `IRC:SP:88-2019`, `IRC:131-2022` | Converts lethal energy impacts into redirectable crashes and shrinks emergency-response delay |

---

## 4. Setup and Run

### Run the Flutter App (`roadster_app/`)
Works immediately in **Offline Engine** mode (no backend setup required), or syncs automatically when FastAPI is running:
```powershell
cd roadster_app
flutter pub get
flutter run -d chrome
```
Run static analysis and automated tests:
```powershell
cd roadster_app
flutter analyze
flutter test
```

### *(Optional)* Run the Live FastAPI Backend (22 OpenAPI Endpoints)
```powershell
pip install -r requirements.txt
python -m uvicorn model.src.05_live_api:app --port 8000
```
Interactive API docs: `http://127.0.0.1:8000/docs`

---

## 5. Data or Components

### Datasets
- **NHAI Selected Indian Highways (Zenodo `16946653`)**: `8,116` raw rows deduplicated to `4,053` unique crashes across `Corridor_A` (NH-9/NH-65 Pune–Solapur), `Corridor_B` (NH-2/NH-19 Barwa-Adda–Panagarh), and `Corridor_C` (NH-544 Chengapally–Walayar).
- **OpenStreetMap NH-544 Vector Geometry**: `164 × 500 m` segments (`82.0 km`), curve deflection angles, and `1,840` rural feeder merges.
- **PM GatiShakti Indian Highways (`gs_highways.bbox.parquet`)**: `10,317` highway segments across 33+ Indian States & UTs (`india_highways.json`).
- **All-India FASTag Toll Corridors**: `1,671` plazas mapped (`101` corridors across `38` NHs bundled).
- **MoRTH 2024–2025 Benchmarks & Live Open-Meteo Weather**.

### Codebase Components
- **Python Backend (`model/src/`)**: `01_preprocess.py`, `02_speed_shock_geometry.py`, `03_train_stretch_ranker.py`, `04_diagnose_and_optimize.py`, `05_live_api.py` (22 endpoints), `weight_space_editor.py`, `drift_guard.py`, `region_brief_builder.py`, `live_stream_simulator.py`.
- **Flutter App (`roadster_app/lib/`)**: `main.dart`, `theme/roadster_theme.dart`, `models/hotspot.dart`, `models/briefs_and_metrics.dart`, `services/roadpulse_repository.dart`, `services/driver_telemetry_service.dart`, `services/driver_voice_service.dart`, `providers/roadster_state.dart`, `screens/` (`home_screen.dart`, `corridor_map_screen.dart`, `risk_analysis_screen.dart`, `safety_simulator_screen.dart`, `reports_screen.dart`, `segment_detail_screen.dart`, `driver_mode_screen.dart`), and `widgets/roadster_widgets.dart`.

---

## 6. Results – Tests, Conditions, Numbers and Limitations

### Quantitative Benchmarks (Strictly Unseen Future Highway Years, `N = 279`)
- **RoadPulse Hybrid + WSP**: **0.8641 ROC-AUC** | **0.8801 PR-AUC** | **77.1% Accuracy** | **96.9% Safety Recall** | **2.49× Lift@Top-20%** (vs. `0.8011` ROC-AUC / `2.05×` Lift for raw crash-count baseline).
- **Dense Corridor B (2017)**: **0.9385 ROC-AUC** | **86.9% Accuracy** | **96.1% Safety Recall** | **2.75× Lift**.
- **Cross-Corridor Transfer (Corridor C)**: **0.9160 ROC-AUC** (up from `0.9076` via HSM `Cx = 0.6868` + LightGBM leaf refit; Brier `0.1263 → 0.1170`).
- **Rule-02 Failure-Mode Slice Audit**:
  - Clear Weather: `0.9689 ROC-AUC` (`89.8%` acc)
  - Wet Weather: `0.6857 ROC-AUC` → **99.0% Safety Recall** via Open-Meteo + WSP Monsoon patch (`0.025–0.113 ms`)
  - Night: `0.7588 ROC-AUC` → **97.6% Safety Recall** via WSP Night patch
- **IRC Guardrails**: **100% compliance** (`60` unsafe mainline speed breakers blocked & redirected).
- **0/1 Knapsack ₹ Optimizer**: **+132.2%** more severe crashes prevented at `₹25L` (`8.5` vs `3.7`), **+102.0%** at `₹50L` (`16.0` vs `7.9`), **+76.2%** at `₹100L` (`31.2` vs `17.7`).
- **Flutter Verification**: `flutter analyze` (**0 issues**) and `flutter test` (**5/5 tests passing** covering 443 segments, 10,317 highways, IRC guardrails, Knapsack, MLOps v2.2 UI, and Driver HUD + Voice cooldowns).

### Limitations & Honesty Safeguards
- **No AADT Exposure Counts**: Historical crash logs lack live traffic-volume (AADT) counts; segments are ranked by Empirical Bayes crash/severity rates and flagged in per-segment **Honesty Cards**.
- **Unverified OSM Lighting Tags**: Where `lit` tags are absent in OpenStreetMap, Honesty Cards explicitly flag `lighting_unverified_osm` for physical night lux verification.
- **Chainage Interpolation on NH-65 & NH-19**: NH-544 uses exact 500 m OSM geometry; NH-65 (Pune–Solapur) and NH-19 (Barwa-Adda–Panagarh) are interpolated from Zenodo 1 km chainage onto PM GatiShakti highway polylines until live state e-DAR GPS feeds are bound.
- **Sparse Rural Specificity Trade-Off**: On low-crash rural stretches (Corridor A), specificity (`28.3%`) is intentionally traded to protect **98.2% fatality recall**.

---

## 7. Demo and Pitch Links

- **GitHub Repository**: https://github.com/Satvik29-0/Roadster
- **120-Second Software Demo & Pitch Video**: [brag-output-2026-12-26-225248/brag.mp4](brag-output-2026-12-26-225248/brag.mp4)
- **Video Poster Thumbnail**: [brag-output-2026-12-26-225248/brag.jpg](brag-output-2026-12-26-225248/brag.jpg)
- **Full Product Requirements & Architecture PRD**: [PRD_ROADSTER.md](PRD_ROADSTER.md)

---

## 8. Team – Who Built What

- **Satvik (`Satvik29-0` · `satvikpadiyala@gmail.com`)**: End-to-end architecture, RoadPulse AI v2.2 ML/WSP/MLOps Drift Guard pipeline, PM GatiShakti & multi-corridor geospatial integration, **ROADSTER** Flutter app (Officer 5-tab suite + Driver Co-Pilot Map & TTS Voice HUD), and Hyperframes product demo video.
