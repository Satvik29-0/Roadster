<div align="center">

<img src="./assets/roadster_banner.jpg" alt="ROADSTER Hero Banner — Rural Crash Intelligence & Driver Co-Pilot" width="100%" />

<br/>
<br/>

<img src="./assets/roadster_logo.jpg" alt="ROADSTER Logo" width="110" />

# ROADSTER: Rural Crash Intelligence & Driver Co-Pilot

**Diagnose the Curve. Optimize the Rupee. Warn the Driver.**

*Powered by **RoadPulse AI `v2.2`** • Built for the **IIT Madras CoERS Road Safety Hackathon 2027** (Theme 1: Safer Speeds on Rural Roads and Highways)*

[![Flutter](https://img.shields.io/badge/Client-Flutter%20%2F%20Dart%203.5%2B-02569B?logo=flutter&logoColor=white)](#9-tech-stack)
[![FastAPI](https://img.shields.io/badge/Backend-FastAPI%20%2B%20SQLite-009688?logo=fastapi&logoColor=white)](#9-tech-stack)
[![ML](https://img.shields.io/badge/ML-5--Model%20Ensemble%20%2B%20WSP-F58220?logo=scikitlearn&logoColor=white)](#11-algorithms--mlops-engine)
[![Hardware](https://img.shields.io/badge/Roadside%20Hardware-%E2%82%B90%20Required-2E8B57)](#5-unique-selling-points--novelty)
[![Code](https://img.shields.io/badge/GitHub-Satvik29--0%2FRoadster-141619?logo=github)](https://github.com/Satvik29-0/Roadster)

[Product Overview](#1-product-overview) •
[Live Demo & GIFs](#2-live-demo-gifs--screens) •
[Submission Docs & Video](#3-pitch-deck-idea-submission--demo-video) •
[System Architecture](#7-system-architecture) •
[TRACE & Algorithms](#6-the-trace-pipeline) •
[Tech Stack](#9-tech-stack) •
[Setup & Run](#14-setup-run--verification) •
[Team](#16-team--work-division)

</div>

---

> [!IMPORTANT]
> **Data & Scope Transparency Notice:** ROADSTER is a working proof of concept built for the IIT Madras CoERS Road Safety Hackathon 2027. As documented in Section 11.4 of [PRD_ROADSTER.md](PRD_ROADSTER.md) and our [Honesty & Limitations](#15-measured-baselines-benchmarks--limitations) section, the crash records currently mapped onto the NH-544 corridor (`2022–2023`, chainage `0–81 km`) are not yet verified as originating from that exact road segment, and live FASTag travel times, drive telemetry, and incident streams are simulated. **Do not use current prototype scores for live field enforcement until P-01 corridor verification is completed.**

---

## 1. Product Overview

**One-Sentence Summary:** ROADSTER turns existing crash logs, OpenStreetMap road geometry, and toll corridor data into **a guardrailed, budget-optimized engineering work order for highway officers** and **real-time geofenced voice alerts for drivers**.

### Core Design Principles
1. **Two-Engine Split (Zero LLM Hallucination):** Statistical machine learning diagnoses and ranks risk; deterministic IRC engineering rules and CMFs prescribe treatments. A banned highway speed breaker can never reach a work order.
2. **Evidence-Grounded Honesty:** Every number traces to a dataset, measured benchmark, or labelled assumption, and every stretch carries an **Honesty Card** stating what must be verified on site (e.g., unverified night lighting in OSM, missing AADT volume).
3. **Zero Roadside Electronics:** Sensing, speed-shock detection, FASTag average-speed enforcement checks, and driver co-pilot alerts require **₹0 in new roadside cameras or radars**.
4. **Offline Parity by Design:** Core ranking, IRC guardrail filtering, and exact `0/1` knapsack budget allocation run locally in Dart inside the Flutter app when the FastAPI server is unreachable.
5. **Officer Decides, System Drafts:** ROADSTER drafts work orders, sanction routing, and BOQs, while keeping human-in-the-loop field verification mandatory.

```mermaid
mindmap
  root((ROADSTER))
    Diagnose
      5-Model Ensemble
      Speed-Shock Geometry
      TreeSHAP Drivers
      Honesty Cards
    Prescribe
      IRC Intervention Catalogue
      Hard Safety Guardrails
      300-200-100m Village Plan
      0/1 Knapsack Optimizer
    Act
      NHAI Work Orders & BOQ
      Circular 12.25/2022 Routing
      Patrol & Toll Helplines
      FASTag Avg Speed Check
    Warn
      Driver Co-Pilot Map
      500m / 1500m Geofences
      Overspeed & Fatal HUD
      en-IN Voice TTS
    Adapt
      Live e-DAR Rescoring
      Weight-Space Patches
      4-Tier MLOps Drift Guard
```

---

## 2. Live Demo, GIFs & Screens

ROADSTER ships inside **one unified Flutter application** with instant switching between **Officer Mode** (5-tab highway intelligence & planning suite) and **Driver Co-Pilot Mode** (Google Maps-style live navigation HUD with real-time speeding & hazard voice notifications).

### 2.1 Animated Demo GIFs (Extracted from `DEMO VIDEO.mp4`)

<table>
  <tr>
    <td align="center" width="25%">
      <b>1. Officer Risk Dashboard</b><br/>
      <img src="./assets/demo_officer_dashboard.gif" alt="Officer Dashboard Demo GIF" width="210" /><br/>
      <sub>NH-544 KPIs, critical locations, village merges, dark stretches & weather alerts</sub>
    </td>
    <td align="center" width="25%">
      <b>2. Highway Intelligence Map</b><br/>
      <img src="./assets/demo_officer_map.gif" alt="Officer Map Demo GIF" width="210" /><br/>
      <sub>All-India & NH-544 500 m risk blocks, corridor filters & sector bottom sheet</sub>
    </td>
    <td align="center" width="25%">
      <b>3. Analysis, Audit & MLOps</b><br/>
      <img src="./assets/demo_officer_analysis.gif" alt="Officer Analysis and MLOps Demo GIF" width="210" /><br/>
      <sub>Hotspot ranking, TreeSHAP drivers, Audit checklist & MLOps v2.2 telemetry</sub>
    </td>
    <td align="center" width="25%">
      <b>4. Driver Co-Pilot (Live Map)</b><br/>
      <img src="./assets/demo_driver_copilot.gif" alt="Driver Co-Pilot Demo GIF" width="210" /><br/>
      <sub>Live movement on NH-544, speed limit vs current speed, red 500 m hazard rings & voice alert</sub>
    </td>
  </tr>
</table>

---

### 2.2 Application Screenshots — Officer & Driver Views

#### Officer Mode (4 Core Views)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="./assets/officer_home.jpg" alt="Officer Home Dashboard" width="220" /><br/>
      <b>Officer Home Dashboard</b><br/>
      <sub>Corridor selector (<code>NH-544 | Tamil Nadu</code>), 4 live KPI cards (242 Critical Locations, 428 Village Merges, 189 Dark Stretches, 6 Weather Alerts), and <code>Corridor Intelligence</code> hero preview.</sub>
    </td>
    <td align="center" width="25%">
      <img src="./assets/officer_map.jpg" alt="Officer Map View" width="220" /><br/>
      <b>All-India & NH-544 Risk Map</b><br/>
      <sub>Interactive OpenStreetMap overlay displaying 83 high-fatal critical blocks across 443 scored 500 m stretches alongside 10,317 PM GatiShakti national highway polylines.</sub>
    </td>
    <td align="center" width="25%">
      <img src="./assets/officer_analysis_hotspots.jpg" alt="Officer Risk Analysis Hotspots" width="220" /><br/>
      <b>Risk Analysis — Hotspots</b><br/>
      <sub>Ranked segments sorted by deaths and composite risk (e.g., <code>NH19-KM-497.0</code>: 9 deaths, 97.9/100 risk, <code>FATAL FLOOR</code>, ₹12.8L package) with TreeSHAP top drivers.</sub>
    </td>
    <td align="center" width="25%">
      <img src="./assets/officer_analysis_briefs.jpg" alt="Officer Risk Analysis Briefs" width="220" /><br/>
      <b>Risk Analysis — Corridor Briefs</b><br/>
      <sub>MoRTH state context (Tamil Nadu #1 NH Accidents, #2 Fatalities) and belt-level plans like <code>Kaniyur – Chengapally</code> with NHAI Circular 12.25/2022 sanction guidance.</sub>
    </td>
  </tr>
</table>

#### Driver Co-Pilot Mode (Real-Time Map, Speeding Detection & Voice Warnings)

<table>
  <tr>
    <td align="center" width="35%">
      <img src="./assets/driver_copilot.jpg" alt="ROADSTER Driver Co-Pilot View" width="260" />
    </td>
    <td valign="top">
      <h3>Google Maps-Style Live Safety Navigation HUD</h3>
      <ul>
        <li><strong>Live Map &amp; Route Tracking:</strong> Renders the highway corridor (<code>NH-544</code> near Walayar / Navakkarai), live vehicle marker, and surrounding feeder roads using <code>flutter_map</code> + OpenStreetMap.</li>
        <li><strong>500 m Red Geofence Hazard Halos:</strong> Pulsing red rings mark high-fatality critical stretches ahead, triggering two-stage warnings:
          <ul>
            <li><em>Approaching Zone (&le; 1,500 m):</em> Preventive banner + spoken warning ahead of the curve or village merge.</li>
            <li><em>Inside Fatal Zone (&le; 500 m):</em> High-priority alert triggered once on entry (state-machine deduplicated).</li>
          </ul>
        </li>
        <li><strong>Real-Time Speeding Detection:</strong> Displays live speed (e.g., <code>62 km/h</code>) directly beside the snapped segment's statutory speed limit sign (<code>80 km/h</code>). Exceeding the limit triggers an overspeed banner and <code>en-IN</code> spoken alert with a 15-second cooldown.</li>
        <li><strong>Hands-Free Voice Toggle &amp; Mode Switch:</strong> One-tap <code>Voice On</code> mute toggle (banners remain visible when muted) and instant switch back to <code>Officer</code> mode.</li>
      </ul>
    </td>
  </tr>
</table>

---

## 3. Pitch Deck, Idea Submission & Demo Video

All competition deliverables are bundled directly in this repository:

| Deliverable | File in Repository | Contents & Purpose |
|---|---|---|
| **Full Demo Video (2:00)** | [`DEMO VIDEO.mp4`](./DEMO%20VIDEO.mp4) | 2-minute end-to-end walkthrough: problem framing, Officer Dashboard, NH-544 Map, Analysis/Audit/MLOps v2.2, Corridor Briefs, and Driver Co-Pilot voice warning demo. |
| **Pitch Deck (12 Slides)** | [`ROADSTER PITCH DECK.pdf`](./ROADSTER%20PITCH%20DECK.pdf) | Problem & MoRTH stats, 5-Stage Highway Flow, Whole System Architecture, 5-Model Ensemble & WSP, IRC 300–200–100 m Village Slowdown, 4-Tier Drift Guard & CURE plot, 0/1 Knapsack Impact, Scalability & Roadmap. |
| **Idea Submission (11 Pages)** | [`ROADSTER — Idea Submission.pdf`](./ROADSTER%20%E2%80%94%20Idea%20Submission.pdf) | Theme 1 alignment, Problem Definition, Affected Road Users & Night Fatigue Window (`23:00–04:00`), Proposed Two-Engine Solution, Novelty, FHWA CMF Road Safety Impact, Verified Datasets & Feasibility. |
| **Full Product & Build Spec** | [`PRD_ROADSTER.md`](PRD_ROADSTER.md) | 1,671-line engineering PRD (`v3.0`): acceptance criteria, data schemas, exact mathematical formulas, 22 API contracts, state machines, test plan, and build backlog. |

<details>
<summary><b>Click to expand inline Video Player (<code>DEMO VIDEO.mp4</code>)</b></summary>
<br/>
<div align="center">
  <video src="./DEMO%20VIDEO.mp4" controls width="340">
    Your Markdown viewer does not support inline video playback. <a href="./DEMO%20VIDEO.mp4">Download or open DEMO VIDEO.mp4 directly</a>.
  </video>
</div>
</details>

---

## 4. Problem Statement & Evidence

**Theme 1: Safer Speeds on Rural Roads and Highways**

| Metric (MoRTH *Road Accidents in India*) | 2024 | 2025 | Operational Implication |
|---|---|---|---|
| **Rural share of road deaths** | 70.8% | **71.5%** (1,32,085 deaths) | Over 7 in 10 fatalities occur on rural stretches |
| **Fatalities from over-speeding** | ~70% | **70.4%** of persons killed | Primary lethal risk factor on uncalibrated corridors |
| **National Highway share** | 1,50,958 crashes (31.0%) / 64,772 deaths | **1,54,622 crashes (30.7%) / 67,644 deaths (36.6%)** | Highways carry disproportionate fatality severity |
| **Rural vs Urban lethality** | — | **41.7 vs 28.2** deaths per 100 crashes | +48% higher fatality rate per rural crash |
| **Tamil Nadu NH Rank** | 20,672 crashes (#1) / 6,376 deaths (#2) | **21,921 crashes (#1) / 6,496 deaths (#2)** | Highest national priority corridor |

```mermaid
pie showData
    title Road Deaths in India (MoRTH 2025)
    "Rural (71.5%)" : 132085
    "Urban (28.5%)" : 52684
```

### Why Existing Operations Fall Short
1. **3-Year Blackspot Lag:** A 500 m stretch is officially notified as a blackspot only *after* accumulating **5 fatal/grievous crashes or 10 deaths over 3 years**. ROADSTER introduces an **Early-Warning tier** below that threshold.
2. **Crash Lists Without Diagnosis:** District Road Safety Committees (DRSCs) and NHAI Project Directors receive raw crash counts without geometric context or root-cause explanations.
3. **Hazardous Mainline Fixes:** Unengineered physical speed breakers placed on ≥ 60 km/h highways cause severe vehicle launch/loss-of-control crashes.
4. **No Point-of-Danger Warning:** Two-wheelers, pedestrians, villagers, and long-haul truck drivers receive zero preventive alerts before entering unlit curves or high-conflict village merges.

### Target Personas & Use Cases

| Persona | Role | Primary Job | Key Screens |
|---|---|---|---|
| **Anitha** | NHAI Project Director / PIU Engineer | Select high-ROI stretches to fix within quarterly ₹ budgets | Home, Map, Simulate, Reports |
| **Ravi** | DRSC Member / Traffic Police | Plan night/wet patrols and log e-DAR incidents | Home, Map, Analysis, e-DAR Form |
| **Murugan** | Long-Haul Truck / Commercial Driver | Receive hands-free hazard & overspeed warnings | Driver Co-Pilot |
| **Judge / Auditor** | CoERS Reviewer / ML Engineer | Verify unseen-year metrics, guardrails, and drift safety | Analysis (Audit / MLOps), Reports |

```mermaid
flowchart LR
    O["Officer (NHAI / Police)"]
    D["Driver (Truck / Car / 2W)"]
    A["ML / Safety Engineer"]
    subgraph ROADSTER
        U1(["Rank 500m Stretches"])
        U2(["Explain Risk + Honesty Card"])
        U3(["Simulate IRC Fix + Guardrail"])
        U4(["Optimize Budget via Knapsack"])
        U5(["Generate NHAI Work Order"])
        U6(["Submit e-DAR Incident"])
        U7(["Score Custom Road CSV"])
        U8(["Receive Geofenced Voice Alerts"])
        U9(["Apply / Rollback WSP Patch"])
        U10(["Audit Model & CURE Drift"])
    end
    O --- U1 & U2 & U3 & U4 & U5 & U6 & U7
    D --- U8
    A --- U9 & U10
```

---

## 5. Unique Selling Points & Novelty

| # | Innovation | What It Does | Technical Proof |
|---|---|---|---|
| **N1** | **Two-Engine Safety Pipeline** | Separates ML diagnosis (5-model ensemble + TreeSHAP) from deterministic prescription (IRC matrix + FHWA CMFs + 0/1 knapsack). | 164 NH-544 segments end-to-end; **60/60** injected unsafe speed-breakers blocked. |
| **N2** | **Speed-Shock Geometry** | Quantifies sudden curve surprise after straight high-speed approaches compounded by rural side-road feeder merges within 65 m. | Computed across 164 OSM blocks on NH-544 (1,840 feeder merges). |
| **N3** | **Reversible Weight-Space Programming (WSP)** | Rank-1 weight edit $W_0' = W_0 + \alpha u v^T$ steers the neural MLP head for monsoon/night or fatigue-truck conditions in **0.025–0.15 ms** with zero retraining. | Wet-night mean probability shift `+0.036` vs dry-day `-0.0025` (fast steering, not claimed as accuracy gain). |
| **N4** | **Honesty Cards by Design** | Attaches explicit caveats (`no_aadt_volume`, `lighting_unverified_osm`, interpolated chainage notes) to every segment work order. | Built per segment in `hotspots_diagnosed.json` and Segment Detail UI. |
| **N5** | **4-Tier MLOps Drift Guard** | Label-free monitoring (PSI, KS, Adversarial AUC, CBPE) → AASHTO CURE plot ($\pm 2\sigma$) → $C_x$ calibration + LightGBM leaf refit → 2-window hysteresis shadow gate. | Snapshot report & MLOps UI built (`PSI 1.92`, `Adv AUC 0.9973`, `Cx 0.6868`); live `drift_guard.py` engine specified for P-04. |

---

## 6. The TRACE Pipeline

ROADSTER implements **TRACE** — **T**elemetry, **R**isk Scoring, **A**daptation, **C**ompliance, and **E**nforcement & Co-Pilot:

```mermaid
flowchart LR
    T["<b>T: Telemetry</b><br/>Crash logs (Zenodo/e-DAR),<br/>OSM geometry, PM GatiShakti,<br/>Open-Meteo, FASTag, GPS"]
    R["<b>R: Risk Scoring</b><br/>13 EB features, 5-model blend,<br/>Speed-Shock fusion,<br/>TreeSHAP drivers"]
    A["<b>A: Adaptation</b><br/>SQLite Bayesian rescore,<br/>WSP rank-1 weight patch,<br/>4-tier CURE drift watch"]
    C["<b>C: Compliance</b><br/>IRC guardrails (zero humps),<br/>FHWA CMF compounding,<br/>0/1 knapsack, PD sanction"]
    E["<b>E: Enforcement</b><br/>NHAI work orders & BOQs,<br/>FASTag avg-speed leads,<br/>500m Driver voice alerts"]
    T --> R --> A --> C --> E
    E -. "new incidents & field outcomes" .-> T
```

| Stage | Inputs | Processing | Outputs | Key Modules |
|---|---|---|---|---|
| **T — Telemetry** | Zenodo NHAI CSV (8,116 rows), OSM JSON, Toll Plazas (101 pairs / 1,671 national plazas), MoRTH | Deduplication (→ 4,053 rows), time/chainage binning, curve & 65 m feeder extraction | Clean crash & geometry CSVs | `01_preprocess.py`, `02_speed_shock_geometry.py` |
| **R — Risk Scoring** | Clean segment tables | 13 highway-agnostic EB & neighbor features, 5-model blend, `0.62*ML + 0.38*Shock` + fatal floor, TreeSHAP | Scored segments + JSON bundle | `03_train_stretch_ranker.py` |
| **A — Adaptation** | Live e-DAR/incidents, WSP presets, new corridor batches | SQLite posterior rescore (`82 ms`), `W0' = W0 + alpha*u*v^T` (`0.15 ms`), CURE drift check | Updated risk scores & drift audit | `05_live_api.py`, `weight_space_editor.py`, `drift_guard.py` *(to build)* |
| **C — Compliance** | Scored segments + ₹ budget (`₹5L–₹500L`) | Hard IRC guardrail block/replace, compound CMF (floor `0.35`), DP 0/1 knapsack, NHAI Circular rules | Safe intervention packages & sanction tier | `04_diagnose_and_optimize.py`, `region_brief_builder.py` |
| **E — Enforcement** | Approved packages, toll timestamps, driver lat/lon/speed | HTML/JSON BOQ work orders, plaza-to-plaza implied speed check, 1500 m / 500 m geofence TTS | Printable BOQs, patrol leads, spoken alerts | `region_brief_builder.py`, `DriverTelemetryService`, `DriverVoiceService` |

---

## 7. System Architecture

### 7.1 System Context

```mermaid
flowchart TB
    officer["Highway Officer<br/>(NHAI PD / PIU / DRSC)"]
    driver["Highway Driver<br/>(Truck / Bus / Car / 2W)"]
    system[["<b>ROADSTER Platform</b><br/>Flutter Client + FastAPI + RoadPulse AI"]]
    z["Zenodo NHAI Crash Records"]
    osm["OpenStreetMap Geometry & Tiles"]
    gs["PM GatiShakti (10,317 NHs)"]
    wx["Open-Meteo Live Weather"]
    ft["Toll Plazas & FASTag Times"]
    morth["MoRTH Annual Tables"]
    edar["e-DAR Incident Stream"]

    officer <--> system
    driver <--> system
    z --> system
    osm --> system
    gs --> system
    wx --> system
    ft --> system
    morth --> system
    edar --> system
```

### 7.2 Container Architecture

```mermaid
flowchart TB
    subgraph client["Flutter Client (Web, Android, iOS, Desktop)"]
        ui["Officer 5-Tab Suite & Driver Co-Pilot HUD"]
        state["RoadsterState (Provider ChangeNotifier)"]
        repo["RoadpulseRepository (REST + Local Parity Engine)"]
        assets[("Bundled JSON Assets<br/>hotspots_diagnosed.json, GatiShakti, Metrics")]
        ui --> state --> repo --> assets
    end

    subgraph server["Python Backend (FastAPI + Uvicorn)"]
        api["05_live_api.py (18 Built + 4 MLOps Endpoints)"]
        wsp["WeightSpaceProgram (weight_space_editor.py)"]
        briefs["region_brief_builder.py (Briefs & Work Orders)"]
        drift["drift_guard.py (4-Tier MLOps — to build)"]
        db[("SQLite<br/>live_incidents")]
        model[("Model Bundle .pkl<br/>5-Model Ensemble + Scaler")]
        api --> wsp
        api --> briefs
        api --> drift
        api --> db
        api --> model
    end

    subgraph offline["Offline ML & Geo Pipeline"]
        p["Scripts 01_preprocess → 04_diagnose_and_optimize"]
    end

    repo <-->|"REST JSON (2.5 s timeout)"| api
    p --> model
    p --> assets
    api -->|"HTTPS"| wx["Open-Meteo API"]
```

### 7.3 Backend Component Architecture

```mermaid
flowchart LR
    subgraph routes["FastAPI Route Groups"]
        r1["<b>Read:</b> /health, /metrics, /hotspots, /briefs/*"]
        r2["<b>Decide:</b> /what-if, /budget/optimize, /work-order/*"]
        r3["<b>Write:</b> /ingest/incident, /ingest/edar, /corridor/ingest-edar-csv"]
        r4["<b>Steer:</b> /wsp/patch, /wsp/rollback"]
        r5["<b>Watch:</b> /drift/status (+ /mlops/* to build)"]
    end

    ls["<b>LiveState</b><br/>In-memory segments, 13 features, active WSP patches"]
    eng["<b>Deterministic Engine</b><br/>IRC Guardrails, CMF Compounding, 0/1 Knapsack"]
    pred["<b>predict_probs_df</b><br/>5-Model Weighted Probability Blend"]
    db[("SQLite<br/>live_incidents")]

    r1 --> ls
    r2 --> eng --> ls
    r3 --> db --> ls
    r4 --> ls
    r5 --> ls
    ls --> pred
```

### 7.4 Flutter App Navigation, Component & Class Model

```mermaid
flowchart TD
    main["main.dart: RoadsterApp"]
    main --> off["Officer Shell (5-Tab Navigation)"]
    main --> drv["DriverModeScreen (Co-Pilot HUD)"]
    off --> h["Home (KPIs, Scope, Weather)"]
    off --> m["CorridorMap (443 Blocks + 10,317 NHs)"]
    off --> a["RiskAnalysis (Ranker, Audit, MLOps, Briefs)"]
    off --> s["SafetySimulator (WSP, What-If, Budget, FASTag, e-DAR)"]
    off --> rp["Reports (NHAI Work Orders, BOQs, CSV Scorer)"]
    rp --> sd["SegmentDetail + Honesty Card"]
    m --> sd
    a --> sd
    drv --> tel["DriverTelemetryService (Geofence & Speed)"]
    drv --> voice["DriverVoiceService (en-IN TTS + Cooldown)"]
    h & m & a & s & rp & drv --> st["RoadsterState"]
    st --> repo["RoadpulseRepository"]
```

```mermaid
classDiagram
    class RoadsterState {
        +bool isLoading
        +bool liveConnected
        +List hotspots
        +List activeWspPatches
        +initialize()
        +applyWspPatch(preset, alpha)
        +setTab(index)
    }
    class RoadpulseRepository {
        +String baseUrl
        +loadInitialData()
        +simulateWhatIf(segment, ids)
        +optimizeBudget(hotspots, budget)
        +checkFastagSpeed(corridor, minutes)
        +submitEdarIncident()
    }
    class DriverTelemetryService {
        +double approachingThresholdM
        +double insideThresholdM
        +evaluate(lat, lon, speed, segments)
        +haversineMeters(a, b, c, d)
    }
    class DriverVoiceService {
        +bool isMuted
        +speakOverspeed(speed, limit)
        +speakFatalZone(segment, distance, inside)
    }
    class HotspotSegment {
        +String segmentId
        +String riskTier
        +double compositeRiskScore
        +int histFatal
        +int designSpeedKmh
    }
    class DriverModeScreen

    RoadsterState --> RoadpulseRepository
    RoadsterState o-- HotspotSegment
    DriverModeScreen --> DriverTelemetryService
    DriverModeScreen --> DriverVoiceService
```

### 7.5 Dual-Mode Online / Offline Parity & Deployment

```mermaid
flowchart TD
    q["App screen requests computation"] --> h{"FastAPI server reachable<br/>within 2.5 s?"}
    h -- "Yes" --> live["Use Live Server Response<br/>(Badge: LIVE)"]
    h -- "No" --> k{"Can Dart Engine compute it<br/>deterministically?"}
    k -- "Yes (Ranking, Guardrails, Knapsack)" --> local["Execute Exact Dart Mirror<br/>(Badge: OFFLINE)"]
    k -- "No (Live Weather, WSP, Drift, CSV)" --> na["Display: Requires Live Server<br/>(PRD P0 Rule: No Placeholder Numbers)"]
```

```mermaid
flowchart LR
    subgraph dev["Hackathon Demo Setup (Working Today)"]
        b["Chrome / Mobile Running Flutter"]
        u["Uvicorn FastAPI on :8000"]
        b <-->|"REST"| u
    end
    subgraph pilot["Production Pilot Deployment (Target)"]
        cdn["Static Web Host (Flutter Web)"]
        phone["Android APK (Driver & Officer)"]
        gw["HTTPS Reverse Proxy + X-API-Key"]
        app["FastAPI Container"]
        vol[("Persistent SQLite / Postgres Volume")]
        cdn --> gw
        phone --> gw
        gw --> app --> vol
    end
```

---

## 8. Key Workflows, Sequences & State Machines

### 8.1 Officer & Driver Journeys

```mermaid
journey
    title Officer Workflow: From Red Pin to Sanctioned Work Order
    section Diagnose
      Open Dashboard & Check Corridor KPIs: 5: Officer
      Inspect Critical 500m Stretches on Map: 4: Officer
      Review TreeSHAP Drivers & Honesty Card: 4: Officer
    section Decide
      Run What-If (Speed Breaker Blocked by Guardrail): 5: Officer
      Optimize Rupee Budget via 0/1 Knapsack: 5: Officer
    section Act
      Generate Printable NHAI Work Order & BOQ: 4: Officer
      Route for PD / RO / HQ Sanction: 4: Officer
```

### 8.2 What-If Simulation with Hard Guardrails

```mermaid
sequenceDiagram
    autonumber
    actor O as Highway Officer
    participant UI as Simulate Tab
    participant R as RoadpulseRepository
    participant API as FastAPI Server
    O->>UI: Select segment & interventions (incl. mainline breaker)
    UI->>R: simulateWhatIf(segment, ids)
    R->>API: POST /what-if
    alt Server Reachable
        API->>API: Run IRC Guardrail, Compound CMF, Cost
        API-->>R: Approved list, Blocked items + reasons
    else Offline Mode
        R->>R: Execute identical IRC Guardrail & CMF in Dart
    end
    R-->>UI: Guardrailed outcome & 3-yr severe crashes prevented
    UI-->>O: Display blocked reason & safe IRC substitute
```

### 8.3 Live e-DAR Incident Ingestion to Instant Rescore

```mermaid
sequenceDiagram
    autonumber
    actor P as Traffic Police / Officer
    participant API as FastAPI
    participant DB as SQLite (live_incidents)
    participant S as LiveState
    participant M as 5-Model Ensemble
    P->>API: POST /ingest/edar (lat, lon, severity, hour, weather)
    API->>API: Validate schema & snap to nearest 500m segment
    API->>DB: INSERT INTO live_incidents
    API->>S: Recompute segment posterior features
    S->>DB: Fetch all live incidents for segment
    S->>M: Predict updated probability (82 ms end-to-end)
    M-->>S: Updated ML probability
    S->>S: Update Composite Score, Tier, ROI & Sanction
    API-->>P: Return Before/After Delta & Drift Status
```

### 8.4 Driver Co-Pilot Real-Time Geofence & Voice Alert Loop

```mermaid
sequenceDiagram
    autonumber
    participant G as GPS / Drive Simulator
    participant T as DriverTelemetryService
    participant UI as DriverModeScreen
    participant V as DriverVoiceService
    loop Every Position Tick
        G->>T: lat, lon, speed_kmh
        T->>T: Snap to nearest segment & compute Haversine distance
        T-->>UI: TelemetrySnapshot (limit, distance, zone state)
        opt Speed > Segment Limit
            UI->>V: speakOverspeed(speed, limit)
            V->>V: Enforce 15 s cooldown & check mute
        end
        opt Fatal Zone State Changed (Approaching <= 1500m / Inside <= 500m)
            UI->>V: speakFatalZone(segment, distance, inside)
        end
    end
```

```mermaid
stateDiagram-v2
    [*] --> Clear
    Clear --> Approaching: "Distance <= 1,500 m"
    Approaching --> Inside: "Distance <= 500 m"
    Inside --> Approaching: "Distance > 500 m"
    Approaching --> Clear: "Distance > 1,500 m"
    note right of Inside
        Speaks warning once upon zone entry
        Banners persist even when TTS muted
    end note
```

### 8.5 Weight-Space Patching, Work Order Lifecycle & MLOps Gate

```mermaid
sequenceDiagram
    actor E as ML / Safety Engineer
    participant API as FastAPI
    participant W as WeightSpaceProgram
    participant S as LiveState
    E->>API: POST /wsp/patch (preset="monsoon_night", alpha=0.45)
    API->>W: Rank-1 edit W0' = W0 + alpha * outer(u, v) (0.15 ms)
    API->>S: Rescore all highway segments
    API-->>E: Return top movers & execution latency
    E->>API: POST /wsp/rollback
    API->>W: Restore base MLP weights
    API->>S: Rescore all segments back to baseline
    API-->>E: Confirm rollback
```

```mermaid
stateDiagram-v2
    [*] --> Monitoring
    Monitoring --> Watch: "1 window breaches PSI / CURE"
    Watch --> Monitoring: "Next window clean"
    Watch --> Evaluate: "2nd consecutive breach (Hysteresis)"
    Evaluate --> Promote: "AUC, Brier & CURE +/-2 sigma pass"
    Evaluate --> Keep: "Any shadow gate check fails"
    Promote --> Monitoring
    Keep --> Monitoring
```

---

## 9. Tech Stack

| Layer | Technology | Version / Pin | Role in ROADSTER |
|---|---|---|---|
| **Mobile & Web UI** | Flutter, Dart, Material 3 | Dart SDK `^3.5.3` | Cross-platform Officer 5-tab suite & Driver Co-Pilot |
| **State Management** | `provider` | `^6.1.2` | `RoadsterState` reactive store (`ChangeNotifier`) |
| **Interactive Maps** | `flutter_map`, `latlong2` | `^7.0.2`, `^0.9.1` | OSM tile layer, 500 m geofence halos, 10,317 NH polylines |
| **Voice Co-Pilot** | `flutter_tts` | `^4.2.0` | Hands-free `en-IN` spoken hazard & overspeed warnings |
| **Networking & Format** | `http`, `intl` | `^1.2.2`, `^0.19.0` | REST client (2.5 s timeout) & Indian ₹ / date formatting |
| **REST Backend** | FastAPI, Uvicorn, Pydantic | `>=0.110`, `>=0.29`, `>=2.6` | High-speed inference, optimization & work-order API |
| **ML & Explainability** | `scikit-learn`, `LightGBM` | **`scikit-learn==1.6.1`** (pinned), `>=4.3` | 5-model tabular ensemble, MLP WSP head, TreeSHAP |
| **Data Engineering** | `pandas`, `NumPy` | `>=2.2`, `>=1.26` | Crash deduplication, Empirical Bayes & geometry ETL |
| **Persistence** | SQLite | Python Stdlib | `live_incidents` persistence & Bayesian rescoring |
| **Language Runtime** | Python | `3.10 – 3.13` | Offline pipeline (`01–04`) & live API server (`05`) |

> [!WARNING]
> **Critical Version Pin (`scikit-learn==1.6.1`):** The serialized `.pkl` ensemble bundle was trained under `scikit-learn 1.6.1`. Newer releases (e.g., `1.10.0`) fail at startup with `No module named '_loss'`. Always install with `"scikit-learn==1.6.1"`.

**Planned Additions (PRD Backlog):** `geolocator` (live device GPS + 100 m road snapping), `pytest` + `httpx` (API contract suite), Docker containerization, and GitHub Actions CI.

---

## 10. Data Design & Entity Model

### 10.1 Data Sources

| Source | Volume / Scope | Use in ROADSTER | Attribution / Licence |
|---|---|---|---|
| **Zenodo NHAI Dataset** ([10.5281/zenodo.16946653](https://zenodo.org/records/16946653)) | 8,116 raw → **4,053** deduplicated records | Historical crash training & segment risk scoring | CC BY 4.0 (Khanum, Kulkarni, Garg, Faheem) |
| **OpenStreetMap (OSM)** | **164** × 500 m NH-544 blocks + 1,840 merges | Curve deflection, feeder counts, map tiles | © OpenStreetMap contributors (ODbL) |
| **PM GatiShakti NH Layer** | **10,317** highway line features (33+ States/UTs) | All-India highway network map overlay | Confirm redistribution terms |
| **Toll Plaza Directory** | **101** pairs on 38 corridors (**1,671** national plazas) | FASTag average-speed checks & patrol contacts | Source terms to be recorded |
| **Open-Meteo API** | Real-time weather feed | Live rain/night patrol multipliers | CC BY 4.0 |
| **MoRTH Annual Reports** | National & State totals (2024–2025) | Evidence benchmarks & region briefs | Government Publication |

### 10.2 Data Pipeline & Entity-Relationship Diagram

```mermaid
flowchart LR
    raw[("Raw CSV / OSM / Tolls")] --> p1["01_preprocess.py<br/>Clean & Deduplicate"]
    p1 --> c[("nhai_crashes_clean.csv<br/>(4,053 rows)")]
    raw --> p2["02_speed_shock_geometry.py<br/>Curves & 65m Feeders"]
    p2 --> g[("nh544_segments_geometry.csv")]
    p2 --> f[("fastag_corridors.json")]
    c --> p3["03_train_stretch_ranker.py<br/>13 EB Features + 5-Model Blend"]
    p3 --> s[("nhai_stretches_scored.csv")]
    p3 --> m[("Model Bundle .pkl + Metrics")]
    s --> p4["04_diagnose_and_optimize.py<br/>IRC Guardrails + 0/1 Knapsack"]
    g --> p4
    f --> p4
    p4 --> hs[("hotspots_diagnosed.json")]
    hs --> api["FastAPI Server"]
    m --> api
    hs --> assets["Flutter App Assets"]
```

```mermaid
erDiagram
    CORRIDOR ||--o{ SEGMENT : contains
    CORRIDOR ||--o{ CRASH : records
    SEGMENT ||--o{ DRIVER_FACTOR : "explained by"
    SEGMENT ||--|{ PACKAGE_ITEM : prescribed
    INTERVENTION ||--o{ PACKAGE_ITEM : "used in"
    SEGMENT ||--o| VILLAGE_PLAN : "may have"
    SEGMENT ||--o{ LIVE_INCIDENT : "rescored by"
    SEGMENT ||--o{ WORK_ORDER : "proposed in"

    CORRIDOR {
        string corridor_id PK
        string nh_no
        float chainage_start_km
        float chainage_end_km
    }
    CRASH {
        string crash_id PK
        string corridor_id FK
        date crash_date
        int hour
        float chainage_km
        boolean is_fatal
        boolean is_grievous
    }
    SEGMENT {
        string segment_id PK
        string corridor_id FK
        float lat
        float lon
        int design_speed_kmh
        float ml_risk_prob
        float speed_shock_score
        float composite_risk_score
        string risk_tier
        int hist_fatal
    }
    INTERVENTION {
        string id PK
        string irc_code
        float cost_lakhs
        float cmf
        string cmf_source
        boolean mainline_allowed
        int deployment_days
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
    WORK_ORDER {
        string work_order_ref PK
        string segment_id FK
        string sanction_tier
        float cost_lakhs
        string status
    }
```

---

## 11. Algorithms & MLOps Engine

### 11.1 Speed-Shock Geometry Score (0–100)
Captures geometric surprise when drivers transition from straight high-speed approaches into sharp bends or dense village side-road merges (within 65 m):

```text
approach_straightness = 1 - min(1, mean(max_curve of previous 3 bins) / 15)
raw_curve             = (1.8 * max_curve + 0.45 * sum_curve) * (0.5 + 0.5 * approach_straightness)
curve_surprise        = clip(100 * raw_curve / P95(raw_curve), 0, 100)
feeder_conflict       = clip(100 * feeders / P95(feeders), 0, 100)
speed_shock           = clip(0.48 * curve_surprise + 0.42 * feeder_conflict
                             + 0.20 * curve_surprise * feeder_conflict / 100, 0, 100)
```

### 11.2 13 Highway-Agnostic Features & 5-Model Ensemble
Models train on **13 Empirical Bayes & spatiotemporal features** (`eb_crashes_per_yr`, `eb_severe_per_yr`, `decayed_sev_per_yr`, `persistence_ratio`, `recent_vs_avg_ratio`, `pct_eb_crashes`, `nbr1_eb_crashes`, `nbr2_eb_crashes`, `nbr2_eb_severe`, `night_rate`, `fatigue_rate`, `heavy_veh_rate`, `bad_weather_rate`) to predict `y_high_risk` (`>= 1` fatal, `>= 2` severe, or `>= 3` total crashes in the next year):

| Ensemble Member | Blend Weight | Role |
|---|---|---|
| **ExtraTrees** (300 trees, depth 6) | `0.30` | Non-linear interaction capture |
| **WSP MLP** (24 ReLU units, 361 params) | `0.30` | Smooth decision surface + live rank-1 weight patching |
| **Logistic Regression** (`C = 0.25`) | `0.18` | Linear calibrated baseline |
| **LightGBM** (150 rounds, 8 leaves) | `0.12` | Fast gradient boosting + **TreeSHAP driver explanations** |
| **HistGradientBoosting** (120 rounds, 8 leaves) | `0.10` | Histogram boosted variance reduction |

### 11.3 Composite Risk Scoring & Fatal Floor

```mermaid
flowchart TD
    p["Ensemble Probability × 100"] --> f["raw = 0.62 × ML + 0.38 × Speed-Shock"]
    f --> q{"Any fatal crash on record?"}
    q -- "Yes" --> fl["score = max(72, raw) [FATAL FLOOR]"]
    q -- "No" --> s["score = raw"]
    fl --> t{"Composite Score Tier"}
    s --> t
    t -- ">= 70" --> c["CRITICAL"]
    t -- "48 to < 70" --> h["HIGH"]
    t -- "30 to < 48" --> md["MODERATE"]
    t -- "< 30" --> l["LOW"]
```

### 11.4 Deterministic IRC Catalogue, Guardrails & 300–200–100 m Village Plan

| ID | Countermeasure | Code Cited | ₹ Lakh | Code CMF | Days |
|---|---|---|---|---|---|
| `IRC_67_CHEVRON` | Curve chevrons & optical speed bars | IRC:67-2022, IRC:35-2015 | 2.5 | 0.68 | 10 |
| `IRC_99_RUMBLE` | Transverse thermoplastic rumble strips | IRC:99-2018 | 1.8 | 0.74 | 7 |
| `IRC_35_SOLAR_LIT` | Solar road studs & junction high-mast | IRC:35-2015, IRC:SP:84 | 4.5 | 0.66 | 14 |
| `IRC_SP84_FEEDER_PKG` | 300-200-100 m transition & side-road speed table | IRC:SP:84, IRC:99-2018 | 3.2 | 0.62 | 14 |
| `IRC_119_WBEAM` | W-beam barrier & hazard markers | IRC:119-2015 | 6.5 | 0.60 | 21 |
| `IRC_35_AUDIO_EDGE` | Audio-tactile edge lines & fatigue signs | IRC:35-2015 | 2.0 | 0.78 | 7 |
| `NHAI_FASTAG_ENF` | FASTag plaza-to-plaza average-speed check | NHAI Digital Process | 0.5 | 0.80 | 3 |
| `UNSAFE_MAINLINE_BREAKER` | Speed breaker on ≥ 60 km/h NH mainline *(blocked)* | **BLOCKED** | 1.0 | 0.85 | 3 |

```mermaid
flowchart TD
    s["Segment Profile"] --> c["Trigger Candidate IRC Rules"]
    c --> g{"Is item banned on >= 60 km/h<br/>NH mainline?"}
    g -- "Yes" --> x["HARD BLOCK + Log Reason<br/>Substitute Feeder Package + Rumble Strips"]
    g -- "No" --> k["Approve Candidate"]
    x --> cap["Cap at 4 items per stretch"]
    k --> cap
    cap --> cmf["Compound CMF = max(0.35, product of CMFs)"]
```

**Auto-Generated 300 m – 200 m – 100 m Village Slowdown Plan** (triggered when `rural_feeder_count >= 2`):
- **300 m before junction:** Advance village warning sign & solar amber blinker.
- **200 m before junction:** Transverse thermoplastic rumble strips & optical speed bars on mainline.
- **100 m before junction:** Raised speed table **on the rural side road only**, stop line, sight-triangle clearing & junction lighting.

### 11.5 Exact 0/1 Knapsack Optimizer & NHAI Sanction Routing

$$\max \sum_{i} \text{prevented}_{i} \cdot x_i \quad \text{subject to} \quad \sum_{i} \text{cost}_i \cdot x_i \le \text{Budget}, \quad x_i \in \{0, 1\}$$

Solved via dynamic programming in `₹0.5L` increments where `prevented_3yr = baseline_severe_3yr × (1 - combined_CMF)`. Sanction routing maps automatically to NHAI Circulars `12.25/2022` & `12.33/2023` (`<= ₹10L` DRSC/PD, `<= ₹25L` Project Director / Regional Officer, `> ₹25L` NHAI HQ).

### 11.6 Weight-Space Steering & 4-Tier MLOps Drift Guard
- **Rank-1 WSP Patch:** $W_0' = W_0 + \alpha \, \hat{u} \hat{v}^T$ over presets `monsoon_night`, `fatigue_truck`, and `rural_feeder_surge` (`0.146 ms` measured).
- **4-Tier MLOps Drift Guard:**
  1. **Detect:** Schema gate, PSI, KS test, Adversarial AUC, CBPE.
  2. **Diagnose:** AASHTO CURE plot with $\pm 2\sigma$ cumulative residual bands.
  3. **Adapt:** HSM calibration factor $C_x$ + LightGBM leaf refit.
  4. **Govern:** 2-window hysteresis, shadow gate (`AUC`, `Brier`, `CURE`), SHA-256 lineage log.

---

## 12. API Specification

Base URL: `http://127.0.0.1:8000` • Interactive Swagger UI: `http://127.0.0.1:8000/docs`

### Built Endpoints (18)

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/health` | Server status, model version, active WSP patches, drift summary |
| `GET` | `/metrics` | Unseen-year model metrics, guardrail audit (`60/60`), MoRTH & corridor stats |
| `GET` | `/hotspots?tier=&limit=` | Ranked 500 m highway segments (`limit` 1–200) |
| `GET` | `/hotspots/{segment_id}` | Single segment details, TreeSHAP drivers, honesty card & contacts |
| `POST` | `/what-if` | Simulate custom intervention set through IRC guardrails & CMF engine |
| `POST` | `/budget/optimize` | Exact `0/1` knapsack allocation (`₹5L – ₹500L`) |
| `GET` | `/weather/live-alerts` | Live Open-Meteo weather multiplier & patrol dispatch priorities |
| `POST` | `/ingest/incident` | Log live incident to SQLite & rescore segment (`~82 ms`) |
| `POST` | `/ingest/edar` | e-DAR schema adapter for police/field incident ingestion |
| `POST` | `/corridor/ingest-edar-csv` | Upload custom road crash CSV (`lat,lon,severity,hour,weather,vehicle_type`) |
| `POST` | `/enforcement/fastag-check` | Plaza-to-plaza implied average speed check (`80` truck/bus, `100` car) |
| `POST` | `/wsp/patch` | Apply rank-1 MLP weight-space preset (`monsoon_night`, `fatigue_truck`, etc.) |
| `POST` | `/wsp/rollback` | Roll back active WSP patches |
| `GET` | `/drift/status` | Live incident PSI drift monitor |
| `GET` | `/briefs/regions` | MoRTH-aligned regional & toll-belt safety briefs |
| `GET` | `/briefs/road/{nh_no}` | Highway-specific operational brief |
| `GET` | `/work-order/{segment_id}` | Structured NHAI work order + BOQ JSON |
| `GET` | `/work-order/{segment_id}/report` | Printable HTML NHAI work order report |

### Planned MLOps Endpoints (`drift_guard.py`, PRD P-04)
- `GET /mlops/drift/full-audit` • `GET /mlops/cure-plot` • `POST /mlops/adapt/run` • `GET /mlops/lineage`

<details>
<summary><b>Example: <code>POST /what-if</code> Request & Guardrail Behavior</b></summary>

```http
POST /what-if
Content-Type: application/json

{
  "segment_id": "NH544-KM-030.5",
  "intervention_ids": ["UNSAFE_MAINLINE_BREAKER", "IRC_67_CHEVRON"]
}
```
Returns `approved_interventions`, `guardrails_blocked` (with statutory reason & substitute), `combined_cmf`, `expected_crash_reduction_pct`, `total_cost_lakhs`, `projected_risk_score_before`, `projected_risk_score_after`, and `expected_severe_prevented_3yr_range`.

</details>

---

## 13. Repository Structure

```text
Roadster/
├── README.md                          # Detailed project documentation (this file)
├── PRD_ROADSTER.md                    # Full Product Requirements & Build Specification (v3.0)
├── DEMO VIDEO.mp4                     # 2-minute walkthrough recording
├── ROADSTER PITCH DECK.pdf            # 12-slide hackathon pitch deck
├── ROADSTER — Idea Submission.pdf     # 11-page Theme 1 idea submission
├── assets/                            # Banner, logo, app screenshots & demo GIFs
│   ├── roadster_banner.jpg
│   ├── roadster_logo.jpg
│   ├── officer_home.jpg
│   ├── officer_map.jpg
│   ├── officer_analysis_hotspots.jpg
│   ├── officer_analysis_briefs.jpg
│   ├── driver_copilot.jpg
│   ├── demo_officer_dashboard.gif
│   ├── demo_officer_map.gif
│   ├── demo_officer_analysis.gif
│   └── demo_driver_copilot.gif
├── requirements.txt                   # Python dependencies (pin scikit-learn==1.6.1)
├── model/
│   ├── data/{raw,processed}/          # Cleaned crashes, OSM geometry, toll corridors
│   ├── outputs/                       # model_metrics.json, hotspots_diagnosed.json, .pkl bundle
│   └── src/
│       ├── 01_preprocess.py
│       ├── 02_speed_shock_geometry.py
│       ├── 03_train_stretch_ranker.py
│       ├── 04_diagnose_and_optimize.py
│       ├── 05_live_api.py
│       ├── weight_space_editor.py
│       ├── region_brief_builder.py
│       └── live_stream_simulator.py
└── roadster_app/
    ├── lib/{models,providers,screens,services,theme,widgets}/
    ├── assets/                        # Bundled JSONs for offline Dart parity
    └── test/                          # Flutter widget & unit tests
```

---

## 14. Setup, Run & Verification

**Prerequisites:** Python `3.10–3.13`, Flutter (Dart `>= 3.5.3`), Chrome / Android device. *(Clone full source from `https://github.com/Satvik29-0/Roadster`.)*

### Option A — App Only (Zero Server Needed — Offline Parity Mode)
```bash
cd roadster_app
flutter pub get
flutter run -d chrome
```

### Option B — Full Live Stack (FastAPI + Flutter)
From the repository root:
```bash
pip install -r requirements.txt "scikit-learn==1.6.1"
python -m uvicorn model.src.05_live_api:app --port 8000
```
Open interactive API docs at `http://127.0.0.1:8000/docs`, then start the Flutter app in another terminal.

### Verification & Simulation Checks
```bash
# Flutter static analysis & unit/widget tests
cd roadster_app
flutter analyze
flutter test
```

```bash
# With the FastAPI server running (adds simulated incidents to local SQLite)
python model/src/live_stream_simulator.py
```

---

## 15. Measured Baselines, Benchmarks & Limitations

All figures below come from committed outputs (`model/outputs/model_metrics.json`) and PRD §20.

### 15.1 Unseen-Year Temporal Validation (`N = 279` 1 km stretches, `57.0%` high-risk)

```mermaid
xychart-beta
    title "Unseen-Year Evaluation (ROC-AUC)"
    x-axis ["Crash Count", "HistGB", "LightGBM", "LogReg", "ExtraTrees", "Ensemble", "MLP"]
    y-axis "ROC-AUC" 0.70 --> 0.90
    bar [0.8011, 0.8183, 0.8302, 0.8420, 0.8636, 0.8641, 0.8721]
```

| Model | ROC-AUC | PR-AUC | Accuracy (Corridor Calibrated) | Lift @ Top 20% |
|---|---|---|---|---|
| Raw Crash Count Baseline | 0.8011 | 0.8151 | — | 2.05× |
| HistGradientBoosting | 0.8183 | 0.8134 | 74.2% | 2.55× |
| LightGBM | 0.8302 | 0.8379 | 72.8% | 2.50× |
| Logistic Regression | 0.8420 | 0.8523 | 77.8% | 2.48× |
| ExtraTrees | 0.8636 | 0.8832 | 78.5% | 2.50× |
| **RoadPulse Ensemble** | **0.8641** | **0.8801** | **78.5%** | **2.49×** |
| MLP (single head after repair) | **0.8721** | **0.8893** | 77.8% | 2.51× |

| Ensemble Operating Point | Accuracy | Recall | Specificity | Stretches Flagged |
|---|---|---|---|---|
| **Corridor-Calibrated Threshold** | **78.5%** | **78.6%** | **78.3%** | 151 / 279 |
| **Safety-First Threshold (`0.2704`)** | 77.1% | **96.9%** | 50.8% | 213 / 279 |

### 15.2 Weak Slices (Transparent Failure Audit)

| Slice | N | ROC-AUC | Specificity | Engineering Note |
|---|---|---|---|---|
| **Clear Weather** | 128 | **0.9689** | 88.2% | Strong discrimination |
| **Daytime** | 164 | **0.8969** | 67.4% | Strong discrimination |
| **Barwa-Adda–Panagarh (NH-19)** | 176 | **0.9385** | 90.5% | High corridor transfer |
| **Pune–Solapur (NH-65)** | 103 | 0.6823 | 58.7% | Weaker temporal transfer |
| **Nighttime** | 115 | 0.7588 | 9.7% | Flags nearly all stretches (threshold `0.37`) |
| **Wet Weather** | 151 | 0.6857 | 5.8% | Flags nearly all stretches (threshold `0.37`) |

### 15.3 Guardrails, Knapsack Optimization & Runtime Speed

- **Guardrail Audit:** `60 / 60` deliberately injected unsafe mainline speed breakers blocked and replaced with IRC-compliant substitutes (`0` violations across `164` segments).
- **0/1 Knapsack Impact (NH-544 Method Demo, Expected Severe Crashes Prevented over 3 Years):**

| Budget | Knapsack Optimizer (Current Code) | Same Packages by Crash Count (1 Segment / km Fair Comparison) |
|---|---|---|
| **₹25 Lakh** | `7.59` prevented | `6.20` vs `5.53` (**+12%**) |
| **₹50 Lakh** | `14.36` prevented | `13.22` vs `11.58` (**+14%**) |
| **₹100 Lakh** | `27.99` prevented | `24.76` vs `20.37` (**+22%**) |

- **Measured API Latency (Single Cloud Test Run):** Ranked hotspots `20 ms` • Budget knapsack `5 ms` • Live incident rescore `82 ms` • WSP rank-1 patch `0.15 ms`.

### 15.4 Known Limitations & PRD P0–P2 Roadmap
- **NH-544 Chainage Mapping (P-01):** Current NH-544 records (`0–81 km`, 2022–2023) include unverified corridor chainages and 1 km→500 m double-counting; treat NH-544 map outputs as illustrative until remapped at 500 m resolution.
- **Fatal Floor Dominance:** On NH-544, every `CRITICAL` tier triggers from the `>= 72` fatal crash floor rather than model score alone (scheduled for separation into score tier + red fatal badge).
- **Exposure & Geometry Gaps:** No AADT traffic volume counts yet; NH-65 and NH-19 use placeholder geometry; street lighting is unverified in OSM across all 164 NH-544 blocks.
- **Assumptions & Simulations:** Costs and FHWA CMFs require local Schedule of Rates validation; FASTag timings, drive mode, and live incidents are simulated (`geolocator` real GPS + road snapping scheduled in P-02).
- **WSP Rollback & Offline Parity:** Rollback restores pre-repair weights rather than post-repair baseline (scheduled fix B7); offline fallback for weather/WSP/CSV will show `Requires Live Server` rather than placeholders (B2); write endpoints need `X-API-Key` auth before public hosting (B11).

---

## 16. Team & Work Division

Built collaboratively for the **IIT Madras CoERS Road Safety Hackathon 2027**:

| Team Member | Role & Focus Area | Key Contributions |
|---|---|---|
| **Satvik** ([@Satvik29-0](https://github.com/Satvik29-0) • `satvikpadiyala@gmail.com`) | **Lead Architect, ML & Backend** | End-to-end TRACE architecture, RoadPulse AI `v2.2` 5-model ensemble & TreeSHAP (`03_train_stretch_ranker.py`), Weight-Space Programming (`weight_space_editor.py`), 4-tier Drift Guard design, and 18-endpoint FastAPI server (`05_live_api.py`). |
| **Seshanth K** | **Geospatial, Data & Geometry Pipeline** | Crash dataset cleaning & deduplication (`01_preprocess.py`), Speed-Shock curve & 65 m rural feeder geometry (`02_speed_shock_geometry.py`), OpenStreetMap & PM GatiShakti 10,317-polyline integration, Empirical Bayes features, and FASTag plaza modeling. |
| **Shafiqur Rahaman** | **Flutter App & Driver Co-Pilot Lead** | Cross-platform Flutter UI (`roadster_app/lib/`), Officer 5-Tab Suite (Dashboard, Map, Risk Analysis, What-If Simulator, Reports), Dart offline parity engine (guardrails & knapsack), and Driver Co-Pilot live map, 500 m / 1500 m geofence engine & `en-IN` voice TTS (`DriverTelemetryService`, `DriverVoiceService`). |
| **Sean Maximus J** | **Safety Rules, Compliance & Documentation** | Deterministic IRC prescription matrix & `0/1` knapsack (`04_diagnose_and_optimize.py`), MoRTH / NHAI Circular `12.25/2022` sanction & BOQ generator (`region_brief_builder.py`), live incident simulator & test validation, Pitch Deck, Idea Submission, and Demo Video production. |

---

<div align="center">

**ROADSTER** — *Intelligence Before Impact.*  
<sub>Built with ❤️ for safer rural highways across India • IIT Madras CoERS Road Safety Hackathon 2027</sub>

</div>
