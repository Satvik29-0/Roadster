# Product Requirements Document (PRD): ROADSTER — Rural Crash Intelligence & Driver Co-Pilot

**Version:** 2.2 (Production Build)  
**Product Name:** ROADSTER (*Rural Crash Intelligence*)  
**AI Core:** RoadPulse AI (`v2.2-wsp-calibrated` + 4-Tier Industry MLOps Drift Guard)  
**Domain:** Rural & National Highway Road Safety (India — NHAI / MoRTH / State PWD / Drivers)  

---

## 1. Executive Summary & Problem Statement

India's National Highways carry high-speed freight and passenger traffic directly through dense rural village clusters, sharp unlit curves, and uncontrolled feeder intersections:

- **70.8%** of all road fatalities in India occur in rural areas, and **~70%** of crashes involve over-speeding.
- National Highways account for **36.6%** of all fatalities on **31%** of accidents (**150,958** NH accidents and **64,772** NH fatalities nationwide in MoRTH 2024; Tamil Nadu ranks **#1** in NH accidents at **20,672** and **#2** in NH fatalities at **6,376**).
- **Reactive Blackspot Bottleneck**: Conventional workflows wait until a 500 m stretch suffers **5 severe/fatal crashes or 10 deaths over 3 years** before declaring an official blackspot.
- **Hardware & Engineering Gap**: District offices lack ₹-crore budgets for roadside radar/CCTV poles everywhere, and ad-hoc local speed breakers on `≥ 60 km/h` NH mainlines create lethal launch hazards.

**ROADSTER** solves this with **zero new roadside hardware**: it fuses historical NHAI crash logs, OpenStreetMap & PM GatiShakti highway geometry, live Open-Meteo weather, and FASTag toll-plaza timestamps into a dual-persona Flutter application (**Officer Intelligence Dashboard** + **Driver Co-Pilot Voice HUD**) backed by a 22-endpoint FastAPI engine.

---

## 2. Product Scope (What We Are Building)

ROADSTER delivers two integrated experiences inside a single cross-platform Flutter codebase (`roadster_app/`) backed by a CPU-only Python FastAPI runtime (`model/src/`):

1. **Officer Mode (5-Tab Engineering & Decision Suite)**:
   - **Home Dashboard**: Corridor selector (`NH-544`, `All-India FASTag`, `Maharashtra`, `Kerala`), 4-card KPI overview, Corridor Intelligence hero card, Quick Actions, Active Weather Alerts, and Server Status / Live-vs-Offline switcher.
   - **All-India & Multi-Corridor Map**: Plots **443 scored highway segments** across **4 states** (`NH-544` TN, `NH-65/NH-9` MH, `NH-19/NH-2` JH–WB) with High-Fatal Critical (`≥ 2` deaths) pins, plus **10,317 PM GatiShakti Indian highway segments** filterable across 33+ States & UTs.
   - **Risk Analysis & MLOps Audit**: Searchable 443-segment ranker with TreeSHAP root-cause bars, Unseen-Future Ensemble & Rule-02 Failure Audit, 100% IRC Guardrail Audit, **4-Tier MLOps Drift Guard** (with AASHTO HSM CURE plot & SHA-256 lineage), and MoRTH 2024 Region/Toll-Belt Briefs.
   - **Safety Simulator**: Weight-Space Programming (WSP) zero-retraining neural patching (`monsoon_night`, `fatigue_truck`, `rural_feeder_surge`), What-If IRC Guardrail Sandbox, exact **0/1 Knapsack ₹ Budget Optimizer**, FASTag plaza-to-plaza speed check, and live e-DAR incident simulator.
   - **NHAI Work Orders & Reports**: Ready-to-sign Project Director (`≤ ₹25L`) & RO work orders with itemized IRC BOQs and custom highway e-DAR CSV scoring.
2. **Driver Co-Pilot Mode (Real-Time Safety HUD)**:
   - Dedicated dark-cockpit full-bleed navigation map with `500 m` High-Fatal Zone geofence halos, moving vehicle marker + live speed tag, oversized speedometer, Indian circular speed-limit sign, floating **OVERSPEEDING** & **HIGH-FATAL ZONE** alerts, spoken **Voice Alerts** (`flutter_tts` with cooldowns/deduplication + Mute toggle), and an NH-544 Drive & Speed Simulator.

---

## 3. System & Technical Architecture

ROADSTER uses a **Dual-Mode Hybrid Architecture**: the Flutter client connects to the 22-endpoint FastAPI server when available, and transparently runs an exact offline Dart engine over bundled JSON assets when disconnected.

```mermaid
flowchart TD
    subgraph Sources["Existing Indian Infrastructure & Open Data (₹0 Hardware)"]
        Z["NHAI Zenodo Crash Logs (4,053 unique)"]
        GS["PM GatiShakti GeoParquet (10,317 NHs)"]
        OSM["OpenStreetMap NH-544 Geometry (164 x 500m)"]
        WX["Open-Meteo Live Weather API"]
        MORTH["MoRTH 2024 Benchmarks (150,958 NH Crashes)"]
    end

    subgraph OfflineML["Offline ML & Geospatial Pipeline (Python 01-04)"]
        P1["01_preprocess.py: Exact Deduplication & Split"]
        P2["02_speed_shock_geometry.py: Curves & 1,840 Feeders"]
        P3["03_train_stretch_ranker.py: 5-Member Hybrid + WSP MLP"]
        P4["04_diagnose_and_optimize.py: TreeSHAP + IRC + 0/1 Knapsack"]
        P1 --> P2 --> P3 --> P4
    end

    subgraph Runtime["Live 3-Speed FastAPI + MLOps Sidecar (05_live_api.py)"]
        API["22 OpenAPI Endpoints (Port 8000)"]
        DB["SQLite (live_incidents.db)"]
        WSP["WeightSpaceProgram (0.025-0.113 ms)"]
        DG["drift_guard.py (4-Tier MLOps Sidecar)"]
        API <--> DB
        API <--> WSP
        API <--> DG
    end

    subgraph Client["ROADSTER Flutter App (roadster_app/)"]
        REPO["RoadpulseRepository (Live HTTP + Offline Dart Engine)"]
        STATE["RoadsterState (ChangeNotifier)"]
        OFFICER["Officer Mode (Home · Map · Analysis · Simulate · Reports)"]
        DRIVER["Driver Co-Pilot HUD (Live Map · Geofence · flutter_tts Voice)"]
        REPO <--> STATE
        STATE --> OFFICER
        STATE --> DRIVER
    end

    Sources --> OfflineML
    OfflineML --> Runtime
    Runtime <-->|"REST JSON (<200ms)"| REPO
    OfflineML -.->|"Bundled JSON Assets (Offline Fallback)"| REPO
```

---

## 4. Complete Tech Stack

| Layer | Technology / Library | Role in ROADSTER |
|---|---|---|
| **Frontend UI** | **Flutter 3.5+ / Dart** (`Material 3`) | Cross-platform Web (Chrome), Android, iOS, Desktop UI |
| **State Management** | `provider` (`ChangeNotifier`) | Reactive state across Officer 5-tab shell & Driver HUD |
| **Interactive Maps** | `flutter_map` + `latlong2` + OpenStreetMap | Corridor polylines, 443 risk pins, `500m` geofence circles, 10,317 India NHs |
| **Voice Alerts** | `flutter_tts` (`en-IN`) | Spoken Driver Co-Pilot overspeed & high-fatal zone warnings |
| **Networking** | `http` (REST JSON, 2.5s timeout) | Live FastAPI sync with automatic offline fallback |
| **Backend API** | **Python FastAPI + Uvicorn + Pydantic** | 22-endpoint low-latency CPU inference & optimization server |
| **ML Ensemble** | `LightGBM`, `ExtraTrees`, `HistGradientBoosting`, `LogisticRegression`, `MLP` | 5-member hybrid risk ranker on 13 highway-agnostic features |
| **Explainability** | Native `TreeSHAP` + Honesty Cards | Per-segment driver attribution & OSM caveat flags |
| **MLOps Sidecar** | `drift_guard.py` (SciPy, NumPy, LightGBM) | Schema Gate, PSI/KS/Wasserstein, Adversarial AUC, CBPE, CURE, HSM `Cx` |
| **Geospatial ETL** | `DuckDB` + WKB Parser | Extraction of 10,317 NHs & multi-corridor mapping from `gs_highways.bbox.parquet` |
| **Persistence** | `SQLite` (`roadpulse_live.db`) | Durable live e-DAR incident ingestion & Empirical Bayes posterior updates |
| **Demo & Video** | `Hyperframes v0.10.75` + `GSAP` + `FFmpeg 9.1` | 120s automated product & software demo video (`brag.mp4`) |

---

## 5. End-to-End TRACE Workflow

**TRACE** (**T**elemetry → **R**isk Scoring → **A**daptation → **C**ompliance → **E**nforcement & Driver Co-Pilot) defines how raw highway signals become life-saving engineering orders and real-time driver warnings:

```mermaid
flowchart LR
    T["T · Telemetry & Ingestion\n• NHAI e-DAR / Crash Logs\n• OSM + PM GatiShakti Geometry\n• Open-Meteo Live Weather\n• Driver GPS & Speed"]
    R["R · Risk Scoring & XAI\n• Empirical Bayes Shrinkage\n• 5-Member Hybrid Ensemble\n• Fatal Severity Floor (>=72)\n• TreeSHAP + Honesty Cards"]
    A["A · Adaptation (WSP & MLOps)\n• 0.048ms WSP Policy Patches\n• 4-Tier Drift Guard\n• HSM Cx Calibration\n• Shadow Challenger Gate"]
    C["C · Compliance & ₹ Budget\n• IRC:99-2018 Guardrail\n• 300-200-100m Feeder Plan\n• Compound CMF (>=0.35)\n• 0/1 Knapsack ₹ Optimizer"]
    E["E · Enforcement & Co-Pilot\n• NHAI PD <=₹25L Work Orders\n• FASTag Speed Corridors\n• Driver Map 500m Geofence\n• Spoken TTS Voice Alerts"]

    T --> R --> A --> C --> E
```

### Live Driver Co-Pilot & e-DAR Sequence

```mermaid
sequenceDiagram
    autonumber
    participant Driver as Driver / Simulator
    participant Geo as DriverTelemetryService
    participant Voice as DriverVoiceService (TTS)
    participant API as FastAPI (05_live_api.py)
    participant DB as SQLite + WSP

    Driver->>Geo: Update (lat, lon, speedKmh)
    Geo->>Geo: Haversine scan across 443 segments
    alt speedKmh > segment.designSpeedKmh
        Geo-->>Driver: Render Red OVERSPEEDING Banner
        Geo->>Voice: speakOverspeed(speed, limit) [15s cooldown]
        Voice-->>Driver: Spoken Audio Warning
    end
    alt distance <= 500m to CRITICAL (histFatal >= 2)
        Geo-->>Driver: Render HIGH-FATAL ZONE Halo & Banner
        Geo->>Voice: speakFatalZone(segment, dist, inside=true)
        Voice-->>Driver: Spoken Fatal Zone Warning
    end
    Note over API,DB: Parallel Officer Live Feed (<200ms)
    API->>DB: POST /ingest/edar -> SQLite insert + EB rescore
    API->>DB: POST /wsp/patch (monsoon_night) -> 0.048ms weight edit
    API-->>Driver: Updated risk scores & weather multiplier
```

### Driver Alert & MLOps Governance State Machines

```mermaid
stateDiagram-v2
    [*] --> Clear
    Clear --> ApproachingFatal : dist <= 1500m to Critical (Fatal>=2)
    ApproachingFatal --> InsideFatal : dist <= 500m (Voice Alert Fired)
    InsideFatal --> ApproachingFatal : dist > 500m
    ApproachingFatal --> Clear : dist > 1500m

    state "MLOps Tier-4 Gate" as Gate {
        [*] --> Monitoring
        Monitoring --> HysteresisWatch : PSI / CURE Breach (1/2)
        HysteresisWatch --> AdaptationEval : Sustained Breach (2/2)
        AdaptationEval --> PromoteChallenger : AUC & Brier & CURE Pass
        AdaptationEval --> KeepFrozenChampion : Stress / Degradation Detected
    }
```

---

## 6. Data Model & Flutter Domain Architecture

```mermaid
erDiagram
    HOTSPOT_SEGMENT ||--o{ TREESHAP_DRIVER : "explained by"
    HOTSPOT_SEGMENT ||--o{ IRC_INTERVENTION : "prescribed"
    HOTSPOT_SEGMENT ||--o| VILLAGE_TRANSITION_PLAN : "has 300-200-100m"
    HOTSPOT_SEGMENT ||--o{ LIVE_INCIDENT : "rescored by"
    INDIA_HIGHWAY ||--o{ HOTSPOT_SEGMENT : "anchors geometry"

    HOTSPOT_SEGMENT {
        string segment_id PK
        string nh_no
        string corridor
        double lat
        double lon
        int design_speed_kmh
        string risk_tier
        double composite_risk_score
        int hist_fatal
        double package_cost_lakhs
        double package_combined_cmf
    }
    LIVE_INCIDENT {
        int id PK
        string ts_utc
        string segment_id FK
        string severity
        int hour
        string weather
        string vehicle_type
    }
    INDIA_HIGHWAY {
        string state
        string road_name
        string agency
        string lane_status
        double length_km
    }
```

```mermaid
classDiagram
    class RoadsterState {
        +bool isLoading
        +bool liveConnected
        +bool isDriverMode
        +List~HotspotSegment~ hotspots
        +List~IndiaHighwaySegment~ indiaHighways
        +DriftGuardReport? driftGuardReport
        +toggleDriverMode(bool)
        +applyWspPatch(preset, alpha)
    }
    class RoadpulseRepository {
        +String baseUrl
        +loadInitialData() InitialBundleData
        +simulateWhatIf(seg, ids) WhatIfResult
        +optimizeBudget(hotspots, budget) BudgetOptimizationResult
        +runMlopsAdaptation() Map
    }
    class DriverTelemetryService {
        +evaluate(lat, lon, speed, segments) DriverTelemetrySnapshot
        +haversineMeters(lat1, lon1, lat2, lon2) double
    }
    class DriverVoiceService {
        +bool isMuted
        +speakOverspeed(speed, limit) Future~bool~
        +speakFatalZone(seg, dist, inside) Future~bool~
    }
    RoadsterState --> RoadpulseRepository
    DriverModeScreen --> DriverTelemetryService
    DriverModeScreen --> DriverVoiceService
```

---

## 7. Core Features & Functional Requirements

| Module | Feature | Verified Specification |
|---|---|---|
| **Home** | Officer Dashboard | Warm cream `#FAF6F0` UI, Roadster logo, interactive Scope Picker, 4 pastel KPI cards, Corridor Intelligence hero card, 2×2 Quick Actions, Live Weather Alerts. |
| **Map** | Multi-State + All-India Map | Defaults to **High-Fatal Critical** (`CRITICAL` + `histFatal >= 2`) with death counts on pins; quick-jump chips for **All 3 Corridors**, **NH-544 (TN)**, **NH-65 (MH)**, **NH-19 (JH–WB)**; **India Highways (`10,317`)** with State/UT filter. |
| **Analysis** | Ranker, Audit, MLOps v2.2, Briefs | Sortable by `Deaths` & `Risk`; TreeSHAP bars; Rule-02 Failure Audit; 100% IRC Guardrail Audit; **4-Tier MLOps Drift Guard** (PSI, Adv AUC, CBPE, CURE plot, HSM `Cx`, Lineage); MoRTH 2024 Briefs. |
| **Simulate** | WSP, What-If, Knapsack, e-DAR | Live WSP (`monsoon_night`, `fatigue_truck`, `rural_feeder_surge`) + 1-click rollback; What-If IRC:99-2018 guardrail blocker; exact 0/1 Knapsack ₹ slider; FASTag speed check; `<200ms` e-DAR ingest. |
| **Reports** | NHAI Work Orders & CSV | Filterable `PD Direct (≤ ₹25L)` work orders with IRC BOQs (`7–21` days); custom highway e-DAR CSV scorer. |
| **Driver HUD** | Co-Pilot Map & Voice Alerts | Dark cockpit HUD, `500m` red geofence halos, live **OVERSPEEDING** & **HIGH-FATAL ZONE** overlays, `flutter_tts` spoken alerts with cooldown/mute, and Drive Simulator. |

---

## 8. USPs, What Is New Beyond the Ask, & Novelty

### Unique Selling Propositions (USPs)
1. **₹0 New Roadside Hardware**: Runs purely on existing Indian highway data (NHAI crash logs, OSM, PM GatiShakti GeoParquet, Open-Meteo, FASTag).
2. **Proactive Pre-Blackspot Detection**: Flags emerging deadly traps *before* 5 severe crashes or 10 deaths accumulate.
3. **100% IRC-Compliant Civil Engineering**: Deterministic guardrails prevent dangerous mainline speed breakers and auto-prescribe `300m–200m–100m` village slowdown zones.

### What Is New Beyond the Original Ask
- **Multi-State Expansion (`443` Scored Segments + `10,317` India Highways)**: Extended beyond the single NH-544 pilot by mapping **NH-65 (Pune–Solapur)** and **NH-19 (Barwa-Adda–Panagarh)** onto `gs_highways.bbox.parquet`, plus an All-India State/UT highway explorer.
- **High-Fatality Critical Focus**: Default filtering to `CRITICAL` stretches with `≥ 2` deaths and displaying death counts directly on map pins.
- **4-Tier MLOps Drift Guard UI (`MLOps v2.2`)**: Live CURE plot visualization, SHAP-weighted PSI, CBPE, HSM `Cx`, and SHA-256 lineage inside the mobile/web app.
- **Dedicated Driver Co-Pilot Mode with Spoken Voice Alerts**: Added a separate high-contrast Driver HUD with `500m` geofence halos and `flutter_tts` spoken warnings.

### Technical Novelty
- **Weight-Space Programming (WSP) on Tabular Neural Heads**: Rank-one weight perturbations on a 361-parameter MLP head adapt risk scoring for monsoon/night/fatigue regimes in **0.025–0.113 ms** on CPU with 1-click rollback—zero retraining.
- **4-Tier Industry Drift Guard Sidecar**: Combines label-free NannyML-style CBPE, AASHTO HSM Cumulative Residuals (CURE) `±2σ` bands, odds-preserving `Cx` calibration (`< 5 ms`), and `< 20 ms` immutable LightGBM leaf refit gated by 2-window hysteresis.

---

## 9. Verified Quantitative Benchmarks

### Model & Safety Performance (`N = 279` Unseen Future Stretches)

```xychart-beta
    title "RoadPulse AI v2.2 — Unseen-Future ROC-AUC & Safety Recall (%)"
    x-axis ["Raw Baseline", "LightGBM", "HistGB", "LogReg", "ExtraTrees", "Hybrid+WSP", "Corridor B"]
    y-axis "Score (%)" 50 --> 100
    bar [80.1, 83.0, 81.8, 84.2, 86.4, 86.4, 93.9]
    line [80.1, 95.0, 95.6, 95.6, 97.5, 96.9, 96.1]
```

| Evaluation Slice | ROC-AUC | Accuracy | Safety Recall | Notes |
|---|---|---|---|---|
| **RoadPulse Hybrid + WSP (Unseen Test, N=279)** | **0.8641** | 77.1% | **96.9%** | Beats `0.8011` raw baseline; `2.49×` Lift@20% |
| **Dense Unseen Corridor B** | **0.9385** | **86.9%** | **96.1%** | `0.9398` PR-AUC; `88.7%` F1 |
| **Cross-Corridor Transfer (Corridor C)** | **0.9160** | — | 95.5% | Up from `0.9076` via HSM `Cx=0.6868` + leaf refit |
| **Rule-02 Audit: Clear vs. Wet Weather** | `0.9689 → 0.6857` | `89.8% → 65.6%` | **99.0% (Wet)** | Mitigated via Open-Meteo + WSP Monsoon patch |
| **Rule-02 Audit: Day vs. Night** | `0.8969 → 0.7588` | `79.9% → 72.2%` | **97.6% (Night)** | Mitigated via WSP Night patch + Honesty Cards |

### 0/1 Knapsack ₹ Budget Optimizer vs. Naive Crash-Count Spend

```xychart-beta
    title "3-Year Severe Crashes Prevented by District Budget (RoadPulse vs. Traditional)"
    x-axis ["Rs 25 Lakhs", "Rs 50 Lakhs", "Rs 100 Lakhs"]
    y-axis "Severe Crashes Prevented (3 Yrs)" 0 --> 35
    bar [8.5, 16.0, 31.2]
    line [3.7, 7.9, 17.7]
```

| District Budget | RoadPulse Knapsack (3 Yrs) | Traditional Spend (3 Yrs) | Extra Safety Gain |
|---|---|---|---|
| **₹25 Lakhs** | **8.5 severe crashes** | 3.7 severe crashes | **+132.2% more** |
| **₹50 Lakhs** | **16.0 severe crashes** | 7.9 severe crashes | **+102.0% more** |
| **₹100 Lakhs** | **31.2 severe crashes** | 17.7 severe crashes | **+76.2% more** |

---

## 10. FastAPI Surface (22 Verified OpenAPI Endpoints)

| Group | Endpoints |
|---|---|
| **Core & Diagnostics (6)** | `GET /health`, `GET /metrics`, `GET /hotspots`, `GET /hotspots/{segment_id}`, `POST /what-if`, `POST /budget/optimize` |
| **Live Ingestion & Enforcement (5)** | `POST /ingest/incident`, `POST /ingest/edar`, `POST /corridor/ingest-edar-csv`, `GET /weather/live-alerts`, `POST /enforcement/fastag-check` |
| **Briefs & Work Orders (4)** | `GET /briefs/regions`, `GET /briefs/road/{nh_no}`, `GET /work-order/{segment_id}`, `GET /work-order/{segment_id}/report` |
| **WSP & Drift (3)** | `POST /wsp/patch`, `POST /wsp/rollback`, `GET /drift/status` |
| **4-Tier MLOps Drift Guard (4)** | `GET /mlops/drift/full-audit`, `GET /mlops/cure-plot`, `POST /mlops/adapt/run`, `GET /mlops/lineage` |

---

## 11. Verification & Quality Assurance

- **Flutter Static Analysis**: `flutter analyze` → **0 issues**.
- **Automated Unit & Widget Suite (`roadster_app/test/widget_test.dart`)**: **5/5 passing tests**:
  1. Offline repository parsing of **443 multi-state segments**, **101 FASTag corridors**, **10,317 India highways**, **150,958 MoRTH 2024 crashes**, **100% IRC guardrail blocking**, and **0/1 Knapsack** optimization.
  2. Full 5-tab `RoadsterApp` rendering + `MLOps v2.2` sub-tab verification.
  3. One-tap switch from Officer Home into `DriverModeScreen` HUD.
  4. `DriverVoiceService` overspeed cooldown & fatal-zone deduplication.
  5. `DriverTelemetryService` Haversine geofencing (`approaching` ≤ 1500m, `inside` ≤ 500m) & overspeed detection.
