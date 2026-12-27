# ROADSTER: Product Requirements and Build Specification

**Rural Crash Intelligence and Driver Co-Pilot**

| Field | Value |
|---|---|
| PRD version | 3.0 |
| Date | 27 December 2026 |
| Hackathon | IIT Madras CoERS Road Safety Hackathon 2027, Theme 1: Safer Speeds on Rural Roads and Highways |
| Code baseline | `Satvik29-0/Roadster`, commit `4de4b00` |
| AI engine | RoadPulse AI `v2.2-wsp-first-prize` |
| Owner | Satvik |

**Status tags used everywhere in this document**

| Tag | Meaning |
|---|---|
| ✅ Built | The code is in the repository |
| 🟡 Partial | The code is there but needs a fix or completion |
| 🔨 Build | Specified here, to be written |

---

## Contents

1. [Product on one page](#1-product-on-one-page)
2. [Problem and evidence](#2-problem-and-evidence)
3. [Users and journeys](#3-users-and-journeys)
4. [Goals and success metrics](#4-goals-and-success-metrics)
5. [What the theme asks and what we add](#5-what-the-theme-asks-and-what-we-add)
6. [USPs and novelty](#6-usps-and-novelty)
7. [TRACE workflow](#7-trace-workflow)
8. [Features and acceptance criteria](#8-features-and-acceptance-criteria)
9. [System architecture](#9-system-architecture)
10. [Tech stack](#10-tech-stack)
11. [Data design](#11-data-design)
12. [Algorithms](#12-algorithms)
13. [API specification](#13-api-specification)
14. [App specification](#14-app-specification)
15. [Key sequences and state machines](#15-key-sequences-and-state-machines)
16. [Quality, safety and security requirements](#16-quality-safety-and-security-requirements)
17. [Software engineering practice](#17-software-engineering-practice)
18. [Build plan](#18-build-plan)
19. [Risk register](#19-risk-register)
20. [Measured baseline](#20-measured-baseline)
21. [Demo script](#21-demo-script)
22. [Glossary and references](#22-glossary-and-references)
23. [Build contracts](#23-build-contracts)

---

## 1. Product on one page

**Vision.** Turn crash records and road geometry that already exist into two things: a funded engineering action for the officer, and a timely warning for the driver.

**One sentence.** ROADSTER ranks dangerous highway stretches, explains why each one is dangerous, proposes a guardrailed package of road fixes within a rupee budget, drafts the work order, and warns drivers as they approach.

```mermaid
mindmap
  root((ROADSTER))
    Diagnose
      Stretch ranking
      Speed Shock geometry
      SHAP drivers
      Honesty cards
    Prescribe
      Intervention catalogue
      IRC guardrails
      Village slowdown plan
      Budget optimizer
    Act
      NHAI work orders
      Sanction routing
      Patrol contacts
      FASTag speed check
    Warn
      Driver map
      Geofence alerts
      Voice alerts
    Adapt
      Live incident rescoring
      Weight space patches
      Drift monitoring
```

**Product principles**

1. Two engines, kept separate: statistics diagnose, rules prescribe.
2. Every number on screen traces to a data source, a measured run or a labelled assumption.
3. A simulated value is always labelled as simulated.
4. Fixes use existing data and low-cost road furniture, with no new roadside electronics for enforcement or sensing.
5. The officer decides. The system drafts, explains and lists what to verify on site.

---

## 2. Problem and evidence

### 2.1 National picture (MoRTH, Road Accidents in India)

| Measure | 2024 | 2025 |
|---|---|---|
| Rural share of road deaths | 70.8% | 71.5% (1,32,085 deaths) |
| Persons killed with over-speeding as cause | about 70% of crashes (organiser's framing) | 70.4% of deaths |
| NH accidents | 1,50,958 (31.0%) | 1,54,622 (30.7%) |
| NH deaths | 64,772 (36.6%) | 67,644 (36.6%) |
| Tamil Nadu NH accidents (rank) | 20,672 (1st) | 21,921 (1st) |
| Tamil Nadu NH deaths (rank) | 6,376 (2nd) | 6,496 (2nd) |

In 2025 a rural crash killed about 41.7 people per 100 crashes, against 28.2 in urban areas.

```mermaid
pie showData
    title Road deaths in India 2025
    "Rural" : 132085
    "Urban" : 52684
```

### 2.2 Operational problem

| Pain | Who feels it | How ROADSTER answers it |
|---|---|---|
| A blackspot is formally recognised only after the harm: 500 m with 5 fatal or grievous crashes, or 10 deaths, in 3 years | NHAI, police, road users | Early-warning tier below the threshold |
| District teams have crash lists but no diagnosis | Project Director, DRSC | Per-stretch drivers and field checklist |
| Budgets are small and spread thin | Project Director, Regional Officer | Knapsack allocation by expected benefit |
| Physical speed breakers on high-speed highways are hazardous | Drivers | Guardrail that blocks them on 60 km/h and faster mainlines |
| Drivers get no warning at the point of danger | Truck, bus, car and two-wheeler riders | Geofenced visual and voice alerts |

---

## 3. Users and journeys

| Persona | Role | Main job | Primary screens |
|---|---|---|---|
| Anitha | NHAI Project Director or PIU engineer | Choose which stretches to fix this quarter | Home, Map, Simulate, Reports |
| Ravi | District road safety committee or traffic police | Plan patrols and report incidents | Home, Map, Analysis, e-DAR form |
| Murugan | Long-haul truck driver | Get warned without looking at the phone | Driver Co-Pilot |
| Reviewer | Hackathon judge | Verify claims quickly | Analysis, Reports, README |

### 3.1 Officer journey

```mermaid
journey
    title Officer: from alert to work order
    section Find
      Open dashboard: 5: Officer
      Check critical stretches on map: 4: Officer
    section Understand
      Read drivers and honesty card: 4: Officer
      Verify caveats on site: 3: Officer, Field engineer
    section Decide
      Test a fix in what-if: 4: Officer
      Set budget and optimise: 5: Officer
    section Act
      Print work order: 4: Officer
      Send for sanction: 3: Officer
```

### 3.2 Driver journey

```mermaid
journey
    title Driver: one trip
    section Start
      Open Driver mode: 4: Driver
      Confirm voice is on: 5: Driver
    section Drive
      Hear fatal zone warning: 4: Driver
      Slow down: 4: Driver
      Hear overspeed warning: 3: Driver
    section Finish
      Leave the zone: 5: Driver
```

### 3.3 Use cases

```mermaid
flowchart LR
    O["Officer"]
    D["Driver"]
    A["Admin or ML engineer"]
    subgraph ROADSTER
        U1(["Rank stretches"])
        U2(["Explain a stretch"])
        U3(["Simulate a fix"])
        U4(["Allocate budget"])
        U5(["Generate work order"])
        U6(["Report incident"])
        U7(["Score a new road CSV"])
        U8(["Receive alerts"])
        U9(["Apply or roll back a patch"])
        U10(["Audit model and drift"])
    end
    O --- U1 & U2 & U3 & U4 & U5 & U6 & U7
    D --- U8
    A --- U9 & U10
```

---

## 4. Goals and success metrics

| # | Goal | Metric | Today | Target |
|---|---|---|---|---|
| G1 | Correct road, correct crashes | Share of mapped crashes whose highway and chainage are verified | NH-544 mapping unverified (see 11.4) | 100% |
| G2 | Rank better than counting crashes | ROC-AUC on unseen years | 0.8641 vs 0.8011 | Keep the gap after data fixes |
| G3 | Never propose a banned fix | Violations after guardrail | 0 of 164 segments | 0 |
| G4 | Reproducible from a clean clone | Fresh install runs the API | Needs a version pin | One command |
| G5 | Fast enough for live use | Incident rescore time | 82 ms measured | under 200 ms |
| G6 | Online and offline agree | Same inputs, same answer | Budget input differs (164 vs 443 segments) | Identical |
| G7 | Driver warned in time | Warning distance before zone centre | 1500 m in simulator | 1500 m on real GPS |

---

## 5. What the theme asks and what we add

Theme 1 is "safer speeds on rural roads and highways". The submission is an idea note, a working proof of concept with a README, a pitch deck and a demo video of up to 2 minutes. These items come from a public listing of the hackathon; confirm them on the CoERS page.

| Theme need | Our core answer | Added beyond the need |
|---|---|---|
| Find where speed is dangerous | Ranked stretches with Speed-Shock geometry | SHAP drivers, honesty cards, early-warning tier |
| Bring speeds down | Calming package and village slowdown plan | Guardrail engine that blocks unsafe proposals |
| Enforce at low cost | FASTag plaza-to-plaza average speed check | No roadside camera needed for this check |
| Warn road users | Driver Co-Pilot with voice | Fatal-zone geofences with alert de-duplication |
| Make it actionable | Work orders | Sanction routing by cost and blackspot status |
| Spend wisely | Budget optimizer | Exact 0/1 knapsack with a baseline comparison |
| Stay current | Live incident rescoring | Reversible weight-space steering and drift monitoring |
| Scale | Highway layer for India | CSV scorer for any road with crash coordinates |

**Where each scoring item is earned** (weights from the same listing)

| Criterion | Weight | Evidence we show |
|---|---|---|
| Road safety impact | 25 | Problem, target users, expected severe crashes prevented with assumptions |
| Proof of concept | 20 | Running app and API from a clean clone |
| Novelty | 10 | Section 6.2 |
| Technical soundness | 10 | Unseen-year test, failure slices, guardrail tests |
| Problem evidence | 10 | Section 2 |
| Feasibility | 10 | Existing data, sanction route, low-cost fixes |
| Demo video | 10 | Section 21 |
| Scalability | 5 | National highway layer and CSV scorer |

---

## 6. USPs and novelty

### 6.1 Unique selling points

| USP | Plain meaning |
|---|---|
| Diagnosis to work order in one flow | The officer goes from a red pin to a printable proposal |
| Guardrails before suggestions reach the user | Rules, not a language model, decide what may be proposed |
| Honest by design | Each stretch carries confidence and "verify on site" notes |
| No new roadside electronics for sensing or enforcement | Crash logs, map geometry, weather and toll timestamps |
| Works without the server | Bundled data plus Dart versions of the budget and guardrail logic |

### 6.2 What is novel

| # | Idea | What it does | Evidence today | How to show it |
|---|---|---|---|---|
| N1 | Two-engine safety pipeline | ML ranks, deterministic rules prescribe, knapsack funds | ✅ 164 segments end to end | One stretch from pin to work order |
| N2 | Speed-Shock geometry | Scores a sharp bend or many side roads after an easy straight | ✅ NH-544 only | Show a high-score and a low-score stretch |
| N3 | Reversible weight-space steering | A rank-one edit raises risk for wet-night profiles with no retraining | ✅ wet-night +0.036, dry-day −0.0025 mean shift | Apply patch, watch ranks move, roll back |
| N4 | Honesty cards | Says what the data cannot tell | ✅ per segment | Open one card |
| N5 | Label-free drift watch with a gated update | Detects when a new road no longer matches training | 🟡 report and screen exist, engine to be built | CURE plot and gate decision |

Describe N3 as **fast steering**, not as an accuracy gain. On the unseen test the neural head scored 0.8731 before the offline repair edit and 0.8721 after it.

---

## 7. TRACE workflow

**TRACE** = **T**elemetry, **R**isk scoring, **A**daptation, **C**ompliance, **E**nforcement and co-pilot.

```mermaid
flowchart LR
    T["T: Telemetry<br/>crash logs, geometry,<br/>weather, live incidents, GPS"]
    R["R: Risk scoring<br/>features, ensemble,<br/>composite score, drivers"]
    A["A: Adaptation<br/>Bayesian update,<br/>weight patches, drift"]
    C["C: Compliance<br/>guardrails, CMF,<br/>budget, sanction"]
    E["E: Enforcement<br/>work orders, FASTag,<br/>driver alerts"]
    T --> R --> A --> C --> E
    E -. "new incidents and outcomes" .-> T
```

| Stage | Input | Processing | Output | Code | Status | Done when |
|---|---|---|---|---|---|---|
| T | Zenodo crash CSV, OSM JSON, toll plazas, MoRTH tables | De-duplicate, parse time and chainage, bin | Clean crash and segment tables | `01_preprocess.py`, `02_speed_shock_geometry.py` | 🟡 raw inputs and corridor tag missing | Re-runs from a clean clone and every record has a verified highway |
| R | Clean tables | 13 features, 5-model ensemble, geometry fusion, SHAP | Scored segments | `03_train_stretch_ranker.py` | 🟡 | Test re-run after the remap |
| A | Live incidents, presets | Posterior update, rank-one patch, drift tests | New scores, drift status | `05_live_api.py`, `weight_space_editor.py`, `drift_guard.py` | 🟡 `drift_guard.py` to build, rollback to fix | Rollback restores scores exactly |
| C | Scored segments, budget | Guardrails, compound CMF, knapsack, sanction rules | Packages and plan | `04_diagnose_and_optimize.py`, `region_brief_builder.py` | ✅ with fixes in 12 | Every CMF and cost has a source |
| E | Packages, driver position | Work order rendering, speed check, geofence | Proposal, alert | `region_brief_builder.py`, Flutter services | 🟡 simulator only | Real GPS alerts on a test drive |

---

## 8. Features and acceptance criteria

### 8.1 Officer mode (five tabs)

| ID | Feature | Acceptance criteria | Status |
|---|---|---|---|
| F-01 | Home dashboard: scope picker, four KPI cards, hero card, quick actions | KPI values equal counts from loaded data | ✅ |
| F-02 | Weather alerts | Shows live Open-Meteo values, or "live weather unavailable"; never a made-up rainfall | 🟡 |
| F-03 | Server status sheet | Shows live or offline, model version, active patches, editable URL | ✅ |
| F-04 | Risk map with tier and corridor filters | Default view lists high-fatal critical stretches with death counts | ✅ |
| F-05 | National highway layer with state filter | 10,317 line features load and filter | ✅ |
| F-06 | Searchable ranker | Search by segment or plaza, sort by deaths then risk | ✅ |
| F-07 | Model audit view | Shows test metrics and failure slices from `model_metrics.json` | ✅ |
| F-08 | Drift view | Values come from a live engine; bundled report is labelled "snapshot" with its date | 🟡 |
| F-09 | Region and toll-belt briefs | MoRTH context and top causes per belt | ✅ |
| F-10 | Weight-space patch with rollback | Applying a preset twice equals applying it once; rollback is exact | 🟡 |
| F-11 | What-if sandbox | A blocked item shows its reason and substitute | ✅ |
| F-12 | Budget planner, ₹10L to ₹200L | Spend never exceeds budget; same result online and offline | 🟡 |
| F-13 | FASTag speed check | Implied speed, limit by class, labelled "simulation" until a real feed exists | 🟡 |
| F-14 | Incident form (e-DAR style) | All fields required; response under 200 ms | 🟡 |
| F-15 | Work orders with bill of quantities | Printable, filterable by sanction tier | ✅ |
| F-16 | Segment detail | Score, drivers, package, blocked items, village plan, honesty card, helplines | ✅ |
| F-17 | Custom road CSV scorer | Online returns ranked blocks and a plan; offline says it cannot score | 🟡 |

### 8.2 Driver Co-Pilot mode

| ID | Feature | Acceptance criteria | Status |
|---|---|---|---|
| D-01 | Full-screen map with route, pins and 500 m halos | Halos drawn for high-fatal critical stretches | ✅ |
| D-02 | Speed readout and limit sign | Limit comes from the snapped segment | 🟡 |
| D-03 | Overspeed banner and voice | Fires above the limit, at most once per 15 s | ✅ |
| D-04 | Fatal-zone banner and voice | "Approaching" at 1500 m or less, "inside" at 500 m or less, once per state | ✅ |
| D-05 | Mute toggle | Silences speech, banners stay | ✅ |
| D-06 | Drive simulator | Replays NH-544 with a speed slider and jump to zone | ✅ |
| D-07 | Real GPS input | Uses device position and speed with permission prompts | 🔨 |
| D-08 | Road snapping | No limit or alert when more than 100 m from a known road | 🔨 |
| D-09 | Vehicle class | Trucks and buses get their own limit | 🔨 |
| D-10 | Tamil and Hindi voice | Same alerts in a chosen language | 🔨 |

### 8.3 Platform and data

| ID | Feature | Acceptance criteria | Status |
|---|---|---|---|
| P-01 | Correct corridor mapping | Each crash record carries its source corridor; chainage verified | 🔨 highest priority |
| P-02 | Reproducible environment | Exact versions pinned; fresh clone starts | 🔨 |
| P-03 | Full pipeline re-run | Download script for raw inputs with checksums | 🔨 |
| P-04 | Drift engine and four endpoints | See 12.11 | 🔨 |
| P-05 | API key on write endpoints | Unauthorised writes return 401 | 🔨 |
| P-06 | Map and data attribution | OpenStreetMap credit visible on both maps | 🔨 |
| P-07 | Continuous integration | Tests run on every push | 🔨 |

---

## 9. System architecture

### 9.1 Context

```mermaid
flowchart TB
    officer["Officer"]
    driver["Driver"]
    system["ROADSTER"]
    z["Zenodo NHAI crash records"]
    osm["OpenStreetMap"]
    gs["PM GatiShakti highway lines"]
    wx["Open-Meteo"]
    ft["Toll plaza list and FASTag times"]
    morth["MoRTH annual tables"]
    edar["e-DAR style incident input"]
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

### 9.2 Containers

```mermaid
flowchart TB
    subgraph client["Flutter client: web, Android, iOS, desktop"]
        ui["Officer and Driver UI"]
        state["RoadsterState"]
        repo["RoadpulseRepository"]
        assets[("Bundled JSON assets")]
        ui --> state --> repo --> assets
    end
    subgraph server["Python server"]
        api["FastAPI app"]
        wsp["WeightSpaceProgram"]
        briefs["Brief and work order builder"]
        drift["Drift guard - to build"]
        db[("SQLite incidents")]
        model[("Model bundle pkl")]
        api --> wsp
        api --> briefs
        api --> drift
        api --> db
        api --> model
    end
    subgraph offline["Offline pipeline"]
        p["Scripts 01 to 04"]
    end
    repo <-->|"REST JSON, 2.5 s timeout"| api
    p --> model
    p --> assets
    api -->|"HTTPS"| wx["Open-Meteo"]
```

### 9.3 Backend components

```mermaid
flowchart LR
    subgraph routes["Routes"]
        r1["Read: health, metrics, hotspots, briefs"]
        r2["Decide: what-if, budget, work order"]
        r3["Write: incident, edar, csv"]
        r4["Steer: wsp patch, rollback"]
        r5["Watch: drift status<br/>mlops routes to build"]
    end
    ls["LiveState<br/>segments, features, patches"]
    eng["Guardrail, CMF, knapsack"]
    pred["predict_probs_df<br/>5-model blend"]
    db[("SQLite")]
    r1 --> ls
    r2 --> eng --> ls
    r3 --> db --> ls
    r4 --> ls
    r5 --> ls
    ls --> pred
```

### 9.4 App components

```mermaid
flowchart TD
    main["main.dart: RoadsterApp"]
    main --> off["Officer shell"]
    main --> drv["DriverModeScreen"]
    off --> h["Home"]
    off --> m["CorridorMap"]
    off --> a["RiskAnalysis"]
    off --> s["SafetySimulator"]
    off --> rp["Reports"]
    rp --> sd["SegmentDetail"]
    m --> sd
    drv --> tel["DriverTelemetryService"]
    drv --> voice["DriverVoiceService"]
    h & m & a & s & rp & drv --> st["RoadsterState"]
    st --> repo["RoadpulseRepository"]
```

### 9.5 Deployment

```mermaid
flowchart LR
    subgraph dev["Demo laptop - works today"]
        b["Chrome running Flutter web"]
        u["Uvicorn on port 8000"]
        b <--> u
    end
    subgraph pilot["Pilot deployment - to build"]
        cdn["Static host for Flutter web"]
        phone["Android app"]
        gw["HTTPS reverse proxy with API key"]
        app["FastAPI container"]
        vol[("Database volume")]
        cdn --> gw
        phone --> gw
        gw --> app --> vol
    end
```

### 9.6 Dual-mode rule

```mermaid
flowchart TD
    q["Screen needs data"] --> h{"API reachable within 2.5 s?"}
    h -- yes --> live["Use server result<br/>badge: LIVE"]
    h -- no --> k{"Can Dart compute it exactly?"}
    k -- yes --> local["Run Dart engine<br/>badge: OFFLINE"]
    k -- no --> na["Show: needs server<br/>no placeholder numbers"]
```

This is the required behaviour. Today the weather, patch, incident, drift-adaptation and CSV calls return fixed placeholder values when offline. Replace them with the `needs server` branch.

---

## 10. Tech stack

| Layer | Technology | Version in repo | Used for |
|---|---|---|---|
| UI | Flutter, Dart, Material 3 | Dart SDK ^3.5.3 | Web and mobile app |
| State | provider | ^6.1.2 | `ChangeNotifier` store |
| Maps | flutter_map, latlong2 | ^7.0.2, ^0.9.1 | Polylines, pins, halos |
| Voice | flutter_tts | ^4.2.0 | `en-IN` speech |
| HTTP | http | ^1.2.2 | REST client |
| Formatting | intl | ^0.19.0 | Numbers and dates |
| API | FastAPI, Uvicorn, Pydantic | ≥0.110, ≥0.29, ≥2.6 | REST server |
| Data | pandas, NumPy | ≥2.2, ≥1.26 | ETL and features |
| ML | scikit-learn | **pin `==1.6.1`** | ExtraTrees, HistGB, LogReg, MLP |
| ML | LightGBM | ≥4.3 | Member model and SHAP values |
| Storage | SQLite | standard library | Live incidents |
| Language | Python | 3.10 to 3.13 | Server and pipeline |

The model bundle was saved with scikit-learn 1.6.1. With 1.10.0 the server fails to start with `No module named '_loss'`.

To add for the build list: `geolocator` (real GPS), `pytest` with `httpx` (API tests), a container file, GitHub Actions.

---

## 11. Data design

### 11.1 Sources

| Source | Content | Licence or term | Credit needed |
|---|---|---|---|
| Zenodo 10.5281/zenodo.16946653 (Khanum, Kulkarni, Garg, Faheem) | 8,116 records from four NHAI segments | CC BY 4.0 | Yes |
| OpenStreetMap | NH-544 geometry and side roads | ODbL | Yes |
| PM GatiShakti highway layer | 10,317 line features | Confirm redistribution terms | Yes |
| Open-Meteo | Current weather | CC BY 4.0, check usage limits | Yes |
| Toll plaza list | Plaza positions and helplines | Record the source and terms | Yes |
| MoRTH annual report | State and national totals | Government publication | Yes |

### 11.2 Data flow

```mermaid
flowchart LR
    raw[("Raw files")] --> p1["01 clean"]
    p1 --> c[("nhai_crashes_clean.csv")]
    raw --> p2["02 geometry"]
    p2 --> g[("nh544_segments_geometry.csv")]
    p2 --> f[("fastag_corridors.json")]
    c --> p3["03 train and score"]
    p3 --> s[("nhai_stretches_scored.csv")]
    p3 --> m[("model bundle and metrics")]
    s --> p4["04 diagnose and optimise"]
    g --> p4
    f --> p4
    p4 --> hs[("hotspots_diagnosed.json")]
    hs --> api["API"]
    m --> api
    hs --> assets["App assets"]
```

### 11.3 Entity model

```mermaid
erDiagram
    CORRIDOR ||--o{ SEGMENT : contains
    CORRIDOR ||--o{ CRASH : records
    SEGMENT ||--o{ DRIVER_FACTOR : "explained by"
    SEGMENT ||--|{ PACKAGE_ITEM : "prescribed"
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
    PACKAGE_ITEM {
        string segment_id FK
        string intervention_id FK
    }
    DRIVER_FACTOR {
        string source
        string factor
        float impact
    }
    VILLAGE_PLAN {
        string zone_300m
        string zone_200m
        string zone_100m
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

`CORRIDOR`, `CRASH.crash_id`, `CRASH.corridor_id`, `INTERVENTION.cmf_source` and `WORK_ORDER.status` are new fields to build.

### 11.4 Corridor mapping: build requirement P-01

The dataset describes four segments:

| Segment | Road | Records | Published chainage |
|---|---|---|---|
| Pune–Solapur | NH-9 (now NH-65) | 2,804 | km 144.4–249.0 |
| Barwa-Adda–Panagarh | NH-2 (now NH-19) | 3,710 | km 398.24–521.12 |
| Chengapally–Walayar | NH-544 | 422 | km 102.035–144.68 and 170.88–183.01 |
| Nagpur Region | not stated | 1,180 | not stated |

The cleaned file has no road-name column. Its row order and counts suggest the 211 rows dated 2023 are Chengapally–Walayar (422 ÷ 2) and the 591 rows dated 2022 are the Nagpur Region (1,180 ÷ 2). The NH-544 map currently joins chainage 0–81 km from **both** blocks: 175 rows from 2023 and 148 from 2022. None of those chainages falls inside the published Chengapally–Walayar ranges.

```mermaid
flowchart TD
    a["Read raw file and keep row source"] --> b["Tag each row with a corridor id"]
    b --> c{"Chainage inside published range?"}
    c -- no --> d["Check chainage reference with dataset authors<br/>exclude until confirmed"]
    c -- yes --> e["Convert chainage to distance along NH-544 polyline"]
    e --> f["Join to 500 m segments once, no copying"]
    f --> g["Re-train, re-score, regenerate assets"]
    g --> h["Spot-check 10 stretches against the source rows"]
```

Also fix:

- **Double counting.** Crash counts are built per 1 km and copied to both 500 m halves, so 323 crashes appear as 646. Bin the crashes at 500 m.
- **Distance along road.** Segment distance uses projection on a straight line between the end points. Use cumulative polyline length.
- **NH-65 and NH-19 geometry.** All 279 segments carry the same geometry values (Speed-Shock 18.0, curve index 3.0, 80 km/h, 4 lanes). Show "geometry not yet measured" until real values exist, and commit the script that builds these files.

---

## 12. Algorithms

### 12.1 Cleaning

Exact-duplicate removal (8,116 rows to 4,053), date and hour parsing, night = 19:00 to 05:59, fatigue = 00:00 to 04:59, severity flags from text or numeric codes, chainage parsing.

### 12.2 Speed-Shock geometry

```
approach_straightness = 1 - min(1, mean(max_curve of previous 3 bins) / 15)
raw_curve             = (1.8*max_curve + 0.45*sum_curve) * (0.5 + 0.5*approach_straightness)
curve_surprise        = clip(100 * raw_curve / P95(raw_curve), 0, 100)
feeder_conflict       = clip(100 * feeders / P95(feeders), 0, 100)        # side roads within 65 m
speed_shock           = clip(0.48*curve_surprise + 0.42*feeder_conflict
                             + 0.20*curve_surprise*feeder_conflict/100, 0, 100)
```

### 12.3 Features and label

13 road-agnostic features: `eb_crashes_per_yr`, `eb_severe_per_yr`, `decayed_sev_per_yr`, `persistence_ratio`, `recent_vs_avg_ratio`, `pct_eb_crashes`, `nbr1_eb_crashes`, `nbr2_eb_crashes`, `nbr2_eb_severe`, `night_rate`, `fatigue_rate`, `heavy_veh_rate`, `bad_weather_rate`.

Label `y_high_risk` = next year has at least 1 fatal crash, or 2 severe crashes, or 3 crashes.

### 12.4 Training and evaluation

```mermaid
flowchart TD
    d[("Clean crashes")] --> tr["Train snapshots<br/>A 2013-14 to 2015<br/>B 2015 to 2016"]
    d --> dv["Dev snapshot<br/>A 2013-15 to 2017"]
    d --> te["Test snapshots, N = 279<br/>B 2015-16 to 2017<br/>A to 2018"]
    tr --> m["Fit 5 models"]
    dv --> w["Repair edit and thresholds"]
    m --> w --> ev["Evaluate on test"]
    te --> ev
    ev --> fin["Refit on all snapshots and save bundle"]
```

| Member | Weight | Main settings |
|---|---|---|
| ExtraTrees | 0.30 | 300 trees, depth 6, min leaf 6 |
| MLP (24 ReLU units, 361 parameters) | 0.30 | alpha 2.0, early stopping |
| Logistic regression | 0.18 | C = 0.25 |
| LightGBM | 0.12 | 150 rounds, 8 leaves, strong regularisation |
| HistGradientBoosting | 0.10 | 120 rounds, 8 leaves |

Build requirement: choose the blend weights on the dev split only, record that in the metrics file, and report the single MLP beside the ensemble.

### 12.5 Composite score and tier

```mermaid
flowchart TD
    p["Ensemble probability x 100"] --> f["raw = 0.62 x ML + 0.38 x Speed-Shock"]
    f --> q{"Any fatal crash on record?"}
    q -- yes --> fl["score = max 72, raw"]
    q -- no --> s["score = raw"]
    fl --> t{"score"}
    s --> t
    t -- "70 or more" --> c["CRITICAL"]
    t -- "48 to under 70" --> h["HIGH"]
    t -- "30 to under 48" --> md["MODERATE"]
    t -- "under 30" --> l["LOW"]
```

**Change to build.** On NH-544 all 52 CRITICAL segments come from the fatal floor, so the model and geometry do not decide that tier. Set the tier from `raw`, show fatality as a separate red badge, and sort by deaths then score.

### 12.6 Explanation

SHAP contributions are computed from the LightGBM member, which holds 12% of the blend. Label them "drivers from the tree model". Geometry facts (side-road count, curve angle) are added as separate factors.

### 12.7 Intervention catalogue

| ID | Intervention | Code cited | ₹ lakh | CMF in code | Days |
|---|---|---|---|---|---|
| `IRC_67_CHEVRON` | Curve chevrons and optical speed bars | IRC:67-2022, IRC:35-2015 | 2.5 | 0.68 | 10 |
| `IRC_99_RUMBLE` | Transverse thermoplastic rumble strips | IRC:99-2018 | 1.8 | 0.74 | 7 |
| `IRC_35_SOLAR_LIT` | Solar road studs and junction high-mast | IRC:35-2015, IRC:SP:84 | 4.5 | 0.66 | 14 |
| `IRC_SP84_FEEDER_PKG` | 300-200-100 m transition and side-road speed table | IRC:SP:84, IRC:99-2018 | 3.2 | 0.62 | 14 |
| `IRC_119_WBEAM` | W-beam barrier and hazard markers | IRC:119-2015 | 6.5 | 0.60 | 21 |
| `IRC_35_AUDIO_EDGE` | Audio-tactile edge lines and fatigue signs | IRC:35-2015 | 2.0 | 0.78 | 7 |
| `NHAI_FASTAG_ENF` | FASTag average-speed check | NHAI digital process | 0.5 | 0.80 | 3 |
| `UNSAFE_MAINLINE_BREAKER` | Speed breaker on NH mainline (test item) | blocked | 1.0 | 0.85 | 3 |

**Change to build (C-01).** Costs and CMF values are assumptions in code. Add `cmf_source`, `cost_source` and `confidence` to each row. Take CMFs from the FHWA CMF Clearinghouse for the matching road type, and costs from the state Schedule of Rates. Transverse rumble strips need particular care: our earlier notes quoted a CMF of 0.987 while the code uses 0.74.

**Citation fixes.** Cite the NH speed-breaker restriction to the MoRTH circulars on removal of speed breakers from National Highways (April and August 2016), after reading them. The code cites "IRC:99-2018 Sec 3.2", which covers horizontal deflections. IRC:SP:88-2019 is the road safety audit manual, so use it for audits, not for barriers or lighting.

### 12.8 Guardrail and package rules

```mermaid
flowchart TD
    s["Segment profile"] --> c["Candidate rules"]
    c --> c1["2+ side roads: feeder package"]
    c --> c2["curve index 45+: chevrons"]
    c --> c3["night share 0.40+ or lighting unverified: studs and light"]
    c --> c4["fatal history or heavy share 0.45+: barrier"]
    c --> c5["fatigue 0.18+ or monotony 70+: edge lines"]
    c --> c6["score 55+: FASTag check"]
    c1 & c2 & c3 & c4 & c5 & c6 --> g{"Banned on mainline<br/>and speed 60+ km/h?"}
    g -- yes --> x["Block, log reason,<br/>substitute feeder package and rumble strips"]
    g -- no --> k["Keep"]
    x --> cap["Keep at most 4 items"]
    k --> cap
    cap --> cmf["Combined CMF = product, floor 0.35"]
```

The pipeline adds the banned item on purpose wherever there are 2 or more side roads, as a guardrail test. Report the result as "all 60 injected unsafe proposals blocked".

**Change to build.** The 4-item cap drops items by list order. Choose the 4 by benefit per rupee and always keep substitutes created by a block.

### 12.9 Village slowdown plan (2 or more side roads)

| Zone | Measure |
|---|---|
| 300 m before | Advance warning sign and solar amber blinker |
| 200 m before | Transverse rumble strips and optical bars on the highway |
| 100 m before | Speed table on the side road only, stop line, sight-triangle clearing, light |

### 12.10 Benefit, budget and sanction

```
baseline_severe_3yr = max(0.4, eb_severe_per_yr * 3 * (0.6 + 0.8 * score/100))
prevented_3yr       = baseline_severe_3yr * (1 - combined_CMF)

maximise  sum(prevented_i * x_i)
subject   sum(cost_i * x_i) <= budget,   x_i in {0, 1}
method    dynamic programming in steps of 0.5 lakh
```

**Change to build.** Compare against a fair baseline: the same packages and costs, chosen by crash count. The current baseline pays ₹12 lakh per stretch for a flat 35% reduction, which inflates the gain.

```mermaid
flowchart TD
    s["Segment counts and score"] --> q1{"severe 5+ or fatal 10+?"}
    q1 -- yes --> n["Meets blackspot threshold"]
    q1 -- no --> q2{"severe 2+ or fatal 1+ or score 68+?"}
    q2 -- yes --> w["Early warning"]
    q2 -- no --> m["Watch"]
    n --> a{"cost 25 lakh or less?"}
    a -- yes --> pd1["Project Director"]
    a -- no --> hq["NHAI HQ through Regional Officer"]
    w --> b{"cost"}
    m --> b
    b -- "10 lakh or less" --> pd2["Project Director"]
    b -- "over 10 to 25 lakh" --> ro["Regional Officer"]
    b -- "over 25 lakh" --> hq
```

The ₹10 lakh and ₹25 lakh limits match the PIB release of 16 June 2023. That release applies the ₹10 lakh power to spots identified by the State Police Chief or District Road Safety Committee, so add an `identified_by` field. Rename `NOTIFIED_BLACKSPOT` to `MEETS_THRESHOLD`, because only MoRTH notifies a blackspot. Count over three consecutive calendar years.

### 12.11 Live adaptation

**Incident update.** Store the incident, rebuild counts for that segment from SQLite, adjust crash-rate and mix features, rescore. Composite score, tier, benefit and sanction update together.

**Weight-space patch.**

```
u = normalised vector over chosen features
v = normalised positive part of hidden-to-output weights
W0' = W0 + alpha * outer(u, v)
```

| Preset | Features |
|---|---|
| `monsoon_night` | night, bad weather, fatigue |
| `fatigue_truck` | fatigue, heavy vehicle, night |
| `rural_feeder_surge` | crash rate, recent ratio, night |

**Fixes to build.**

1. Rollback restores weights saved *before* the offline repair edit, so scores after rollback differ from the start on all 164 segments (up to 0.040 in probability). Save the base weights after the repair.
2. Repeated patches stack. Keep a set of active presets and rebuild from base each time.

**Drift guard (`drift_guard.py`, to build).**

```mermaid
flowchart LR
    t1["Tier 1: detect<br/>schema gate, PSI, KS,<br/>adversarial AUC, CBPE"]
    t2["Tier 2: diagnose<br/>CURE plot with 2 sigma bands"]
    t3["Tier 3: adapt<br/>calibration factor Cx,<br/>LightGBM leaf refit"]
    t4["Tier 4: govern<br/>2-window hysteresis,<br/>shadow gate, SHA-256 log"]
    t1 --> t2 --> t3 --> t4
```

The bundled report shows weighted PSI 1.92, adversarial AUC 0.9973, 98.3% of CURE points outside 2 sigma and Cx 0.6868. The engine must regenerate these. Its evaluation target is "at least one severe crash last year", which the input features already contain. Use a later year's outcome instead, and quote no cross-corridor accuracy until that is done.

### 12.12 FASTag speed check

`implied speed = road km / travel time`. Limit 80 km/h for truck and bus, 100 km/h otherwise. Build requirements: order plazas by chainage (today by longitude), use road distance (today straight line × 1.12), take limits from the posted notification for that stretch, and treat output as a lead for patrol until a legal data feed exists.

---

## 13. API specification

Base URL `http://127.0.0.1:8000`, JSON, interactive docs at `/docs`.

### 13.1 Built endpoints (18)

| Method | Path | Purpose |
|---|---|---|
| GET | `/health` | Status, version, patches, drift |
| GET | `/metrics` | Model metrics, guardrail audit, MoRTH, corridors |
| GET | `/hotspots?tier=&limit=` | Ranked segments (limit 1–200) |
| GET | `/hotspots/{segment_id}` | One segment |
| POST | `/what-if` | Guardrailed package effect |
| POST | `/budget/optimize` | Knapsack plan, budget ₹5L–₹500L |
| GET | `/weather/live-alerts` | Weather multiplier and patrol list |
| POST | `/ingest/incident` | Add incident and rescore |
| POST | `/ingest/edar` | e-DAR style adapter |
| POST | `/corridor/ingest-edar-csv` | Score any road CSV |
| POST | `/enforcement/fastag-check` | Average speed check |
| POST | `/wsp/patch` | Apply preset |
| POST | `/wsp/rollback` | Remove patches |
| GET | `/drift/status` | Simple PSI on live incidents |
| GET | `/briefs/regions` | Region briefs |
| GET | `/briefs/road/{nh_no}` | One road brief |
| GET | `/work-order/{segment_id}` | Work order JSON |
| GET | `/work-order/{segment_id}/report` | Printable HTML |

### 13.2 To build

| Method | Path | Returns |
|---|---|---|
| GET | `/mlops/drift/full-audit` | Tier 1 and 2 report |
| GET | `/mlops/cure-plot` | CURE series and bands |
| POST | `/mlops/adapt/run` | Cx, refit metrics, gate decision |
| GET | `/mlops/lineage` | Signed event log |

### 13.3 Example: what-if

```http
POST /what-if
Content-Type: application/json

{"segment_id": "NH544-KM-030.5",
 "intervention_ids": ["UNSAFE_MAINLINE_BREAKER", "IRC_67_CHEVRON"]}
```

Response fields: `approved_interventions`, `guardrails_blocked`, `combined_cmf`, `expected_crash_reduction_pct`, `total_cost_lakhs`, `projected_risk_score_before`, `projected_risk_score_after`, `expected_severe_prevented_3yr`, `expected_severe_prevented_3yr_range`.

### 13.4 Request rules to build

| Rule | Detail |
|---|---|
| Required fields | `/ingest/edar` currently has a default for every field, so an empty body logs a fatal crash |
| Enumerations | `severity`, `weather`, `vehicle_type` accept listed values only |
| Location bound | Reject coordinates more than 500 m from any known segment |
| Auth | `X-API-Key` on every POST that changes state |
| CORS | List allowed origins |
| Errors | 400 invalid input, 401 no key, 404 unknown id, 422 schema error |

---

## 14. App specification

### 14.1 Navigation

```mermaid
flowchart TD
    home["Home"] --> map["Map"]
    home --> an["Analysis"]
    home --> sim["Simulate"]
    home --> rep["Reports"]
    home -->|"Driver pill"| drv["Driver Co-Pilot"]
    drv -->|"back"| home
    map -->|"pin, then sheet"| det["Segment detail"]
    an --> det
    rep --> det
    an --> an1["Ranker"] & an2["Model audit"] & an3["Drift"] & an4["Briefs"]
    sim --> s1["Patch and what-if"] & s2["Budget"] & s3["FASTag and incident"]
```

### 14.2 Class model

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

### 14.3 Design tokens

| Token | Hex | Use |
|---|---|---|
| background | `#FAF6F0` | Officer screens |
| charcoal | `#141619` | Text |
| orange | `#F58220` | Brand and HIGH |
| critical | `#D9381E` | CRITICAL and alerts |
| moderate | `#D99B26` | MODERATE |
| low | `#2E8B57` | LOW |

Accessibility: pair every tier colour with its text label, keep touch targets at 48 px or more, and keep driver text readable at arm's length.

---

## 15. Key sequences and state machines

### 15.1 What-if with guardrail

```mermaid
sequenceDiagram
    autonumber
    actor O as Officer
    participant UI as Simulate tab
    participant R as Repository
    participant API as FastAPI
    O->>UI: Select stretch and fixes
    UI->>R: simulateWhatIf
    R->>API: POST /what-if
    alt server reachable
        API->>API: Guardrail, CMF, cost
        API-->>R: Approved and blocked items
    else offline
        R->>R: Same rules in Dart
    end
    R-->>UI: Result
    UI-->>O: Show reason for each block
```

### 15.2 Incident to updated map

```mermaid
sequenceDiagram
    autonumber
    actor P as Police or officer
    participant API as FastAPI
    participant DB as SQLite
    participant S as LiveState
    participant M as Ensemble
    P->>API: POST /ingest/edar
    API->>API: Validate and snap to segment
    API->>DB: Insert incident
    API->>S: Recompute segment
    S->>DB: Read all incidents for segment
    S->>M: Predict
    M-->>S: Probability
    S->>S: Score, tier, benefit, sanction
    API-->>P: Before, after, drift status
```

### 15.3 Driver alert

```mermaid
sequenceDiagram
    autonumber
    participant G as GPS or simulator
    participant T as TelemetryService
    participant UI as Driver screen
    participant V as VoiceService
    loop every update
        G->>T: lat, lon, speed
        T->>T: Nearest segment and fatal zone
        T-->>UI: Snapshot
        opt speed above limit
            UI->>V: speakOverspeed
            V->>V: 15 s cooldown
        end
        opt zone state changed
            UI->>V: speakFatalZone
        end
    end
```

### 15.4 Patch and rollback

```mermaid
sequenceDiagram
    actor E as Engineer
    participant API as FastAPI
    participant W as WeightSpaceProgram
    participant S as LiveState
    E->>API: POST /wsp/patch
    API->>W: Edit input weights
    API->>S: Rescore all
    API-->>E: Top movers and time taken
    E->>API: POST /wsp/rollback
    API->>W: Restore base weights
    API->>S: Rescore all
    API-->>E: Back to baseline
```

### 15.5 Driver proximity states

```mermaid
stateDiagram-v2
    [*] --> Clear
    Clear --> Approaching: distance 1500 m or less
    Approaching --> Inside: distance 500 m or less
    Inside --> Approaching: distance over 500 m
    Approaching --> Clear: distance over 1500 m
    note right of Inside
        Speak once on entry
    end note
```

### 15.6 Work order life cycle (status field to build)

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> FieldCheck: officer requests audit
    FieldCheck --> Draft: facts differ
    FieldCheck --> Submitted: verified
    Submitted --> Sanctioned
    Submitted --> Draft: returned
    Sanctioned --> Deployed
    Deployed --> Audit14: day 14 sign-off
    Audit14 --> Audit3M: month 3 speed check
    Audit3M --> Audit12M: month 12 crash review
    Audit12M --> [*]
```

### 15.7 Model update gate

```mermaid
stateDiagram-v2
    [*] --> Monitoring
    Monitoring --> Watch: one window breached
    Watch --> Monitoring: next window clean
    Watch --> Evaluate: second breach
    Evaluate --> Promote: AUC, Brier and CURE all pass
    Evaluate --> Keep: any check fails
    Promote --> Monitoring
    Keep --> Monitoring
```

---

## 16. Quality, safety and security requirements

### 16.1 Non-functional requirements

| ID | Area | Requirement | Measured today |
|---|---|---|---|
| NFR-1 | Speed | `/hotspots` under 100 ms | 20 ms median |
| NFR-2 | Speed | Budget plan under 500 ms | 5 ms median (164 segments) |
| NFR-3 | Speed | Incident rescore under 200 ms | 82 ms |
| NFR-4 | Speed | Patch edit under 5 ms | 0.146 ms |
| NFR-5 | Availability | App opens and ranks with no server | Yes. Map tiles still need internet |
| NFR-6 | Integrity | Model file checksum verified before loading | To build |
| NFR-7 | Privacy | No driver location stored or sent by default | Keep when GPS is added |
| NFR-8 | Driver safety | Voice first, no typing or popups while moving | Keep |

Times were measured once on a cloud test machine and will differ on other hardware.

### 16.2 Safety requirements

```mermaid
requirementDiagram
    requirement correct_data {
        id: SR1
        text: "Every mapped crash belongs to that road"
        risk: high
        verifymethod: inspection
    }
    requirement no_banned_fix {
        id: SR2
        text: "No speed breaker on a 60 kmh or faster mainline"
        risk: high
        verifymethod: test
    }
    requirement no_fake_values {
        id: SR3
        text: "Offline screens never show invented values"
        risk: high
        verifymethod: test
    }
    requirement safe_writes {
        id: SR4
        text: "Only authorised users change risk scores"
        risk: medium
        verifymethod: test
    }
    element pipeline {
        type: "python scripts"
    }
    element guardrail {
        type: "rule engine"
    }
    element app {
        type: "flutter client"
    }
    element api {
        type: "fastapi server"
    }
    pipeline - satisfies -> correct_data
    guardrail - satisfies -> no_banned_fix
    app - satisfies -> no_fake_values
    api - satisfies -> safe_writes
```

---

## 17. Software engineering practice

### 17.1 Repository layout

```
Roadster/
├── README.md
├── PRD_ROADSTER.md
├── requirements.txt
├── model/
│   ├── data/{raw,processed}/
│   ├── outputs/
│   ├── src/
│   │   ├── 01_preprocess.py
│   │   ├── 02_speed_shock_geometry.py
│   │   ├── 03_train_stretch_ranker.py
│   │   ├── 04_diagnose_and_optimize.py
│   │   ├── 05_live_api.py
│   │   ├── weight_space_editor.py
│   │   ├── region_brief_builder.py
│   │   ├── live_stream_simulator.py
│   │   └── drift_guard.py          (to add)
│   └── tests/                      (to add)
├── scripts/fetch_data.py           (to add)
└── roadster_app/
    ├── lib/{models,providers,screens,services,theme,widgets}/
    ├── assets/
    └── test/
```

Also move the intervention catalogue into one JSON file read by the pipeline, the API and the app. It is currently written out three times.

### 17.2 Branching

```mermaid
gitGraph
    commit id: "baseline 4de4b00"
    branch fix-data
    commit id: "corridor tags"
    commit id: "500 m binning"
    checkout main
    merge fix-data
    branch fix-run
    commit id: "pin versions"
    commit id: "rollback fix"
    checkout main
    merge fix-run
    branch feat-drift
    commit id: "drift guard"
    checkout main
    merge feat-drift
    commit id: "demo release"
```

### 17.3 CI pipeline (to build)

```mermaid
flowchart LR
    push["Push or pull request"] --> py["Python: install pinned, pytest"]
    push --> fl["Flutter: analyze, test"]
    py --> smoke["Start API and run live_stream_simulator"]
    fl --> build["Build web"]
    smoke --> gate{"All green?"}
    build --> gate
    gate -- yes --> merge["Merge"]
    gate -- no --> stop["Block"]
```

### 17.4 Test plan

| Test | Level | Checks | Status |
|---|---|---|---|
| T-01 Offline load | Unit | 443 segments, 101 corridors, 10,317 lines, guardrail, knapsack | ✅ |
| T-02 Five tabs render | Widget | Navigation and drift sub-tab | ✅ |
| T-03 Driver switch | Widget | Co-pilot HUD appears | ✅ |
| T-04 Voice cooldown | Unit | No repeat speech | ✅ |
| T-05 Geofence | Unit | Inside and approaching | ✅ |
| T-06 Corridor integrity | Data | Every row's chainage fits its corridor | 🔨 |
| T-07 No double count | Data | Segment counts add up to source counts | 🔨 |
| T-08 Guardrail | API | Banned item always blocked at 60 km/h and above | 🔨 |
| T-09 Knapsack parity | API and Dart | Same input gives same plan | 🔨 |
| T-10 Rollback | API | Scores equal the start exactly | 🔨 |
| T-11 Input validation | API | Empty and invalid bodies rejected | 🔨 |
| T-12 Clean clone | System | Install and start in a fresh environment | 🔨 |

### 17.5 Definition of done

Code reviewed, tests added and passing, numbers in documents regenerated from committed outputs, assumptions labelled, README updated.

---

## 18. Build plan

### 18.1 Priority order

```mermaid
flowchart TD
    p0["P0: trust<br/>corridor mapping, double count,<br/>version pin, placeholder values,<br/>wrong citations, demo links"]
    p1["P1: correctness<br/>rollback, tiers, fair baseline,<br/>sourced CMF and cost, input rules"]
    p2["P2: completeness<br/>drift engine, real GPS,<br/>API key, CI"]
    p3["P3: reach<br/>geometry for NH-65 and NH-19,<br/>Tamil and Hindi voice, pilot hosting"]
    p0 --> p1 --> p2 --> p3
```

### 18.2 Backlog

| Task | Priority | Depends on | Acceptance |
|---|---|---|---|
| B1 Pin scikit-learn 1.6.1 | P0 | none | Fresh clone starts |
| B2 Remove placeholder offline values | P0 | none | T-01 and manual offline check |
| B3 Publish video and deck, add links | P0 | none | Links open while signed out |
| B4 Tag corridors and remap NH-544 | P0 | raw file | T-06 |
| B5 Bin at 500 m | P0 | B4 | T-07 |
| B6 Fix citations and alert wording | P0 | none | Each code checked against its title |
| B7 Fix rollback and stacking | P1 | B1 | T-10 |
| B8 Tier from score, fatal badge | P1 | B4 | Critical list changes with model |
| B9 Fair budget baseline | P1 | B5 | Both baselines shown |
| B10 Source CMFs and costs | P1 | none | No unsourced row |
| B11 Validate writes and add API key | P1 | none | T-11 |
| B12 `drift_guard.py` and endpoints | P2 | B4 | Report regenerates |
| B13 Real GPS and road snapping | P2 | none | Test drive log |
| B14 CI and data download script | P2 | B1 | Green on main |
| B15 Real geometry for other corridors | P3 | B4 | Values differ by segment |

### 18.3 Proposed schedule

The dates come from public listings: shortlist on 28 December, online presentations in the first week of January, results on 9 January. Adjust to your capacity, and check whether code may change after the 20 December submission.

```mermaid
gantt
    title ROADSTER plan to presentation
    dateFormat YYYY-MM-DD
    axisFormat %d %b
    tickInterval 2day
    section P0 trust
    Pin versions and clean offline values :a1, 2026-12-27, 1d
    Video, deck and links                 :a2, 2026-12-27, 2d
    Corridor remap and re-train           :a3, 2026-12-28, 3d
    section P1 correctness
    Rollback, tiers, baseline             :b1, after a3, 2d
    Sources for CMF and cost              :b2, 2026-12-29, 3d
    section Present
    Regenerate numbers and rehearse       :c1, after b1, 2d
    Presentation window                   :milestone, m1, 2027-01-04, 0d
    Results at Bhubaneswar                :milestone, m2, 2027-01-09, 0d
```

---

## 19. Risk register

| ID | Risk | Likelihood | Impact | Response |
|---|---|---|---|---|
| R1 | A judge traces NH-544 deaths to another road | High | Very high | B4 first; until then call the map a method demo |
| R2 | Server fails to start on a judge's machine | High | High | B1 |
| R3 | Claimed numbers or modules not found in code | High | High | Regenerate from committed outputs |
| R4 | Offline placeholder shown as live data | Medium | High | B2 |
| R5 | No traffic volume data | Certain | Medium | Say so on each card; request AADT |
| R6 | CMF values do not transfer to Indian roads | Medium | Medium | Ranges and local before-after study |
| R7 | Driver distraction | Low | High | Voice first, minimal touch |
| R8 | Public write endpoints abused | Medium | Medium | B11 |
| R9 | FASTag timing data not accessible | High | Medium | Present as a proposal needing NHAI data access |

```mermaid
quadrantChart
    title Risk priority
    x-axis Low likelihood --> High likelihood
    y-axis Low impact --> High impact
    quadrant-1 Act now
    quadrant-2 Prepare
    quadrant-3 Accept
    quadrant-4 Manage
    "R1 wrong road": [0.86, 0.96]
    "R2 start failure": [0.80, 0.82]
    "R3 claim mismatch": [0.74, 0.76]
    "R4 placeholders": [0.56, 0.72]
    "R5 no AADT": [0.88, 0.52]
    "R6 CMF transfer": [0.55, 0.55]
    "R7 distraction": [0.22, 0.80]
    "R9 FASTag access": [0.78, 0.40]
```

---

## 20. Measured baseline

Values below come from committed output files or from running the committed code. NH-544 figures depend on the mapping in 11.4 and will change after P-01.

### 20.1 Unseen-year test (N = 279, 57.0% high-risk)

| Model | ROC-AUC | PR-AUC | Accuracy | Lift at top 20% |
|---|---|---|---|---|
| Raw crash count | 0.8011 | 0.8151 | n/a | 2.05 |
| LightGBM | 0.8302 | 0.8379 | 72.8% | 2.50 |
| HistGradientBoosting | 0.8183 | 0.8134 | 74.2% | 2.55 |
| Logistic regression | 0.8420 | 0.8523 | 77.8% | 2.48 |
| ExtraTrees | 0.8636 | 0.8832 | 78.5% | 2.50 |
| MLP after repair | 0.8721 | 0.8893 | 77.8% | 2.51 |
| **Ensemble** | **0.8641** | **0.8801** | **78.5%** | **2.49** |

The accuracy column is at the corridor-calibrated threshold. The ensemble has two operating points, and a claim must take accuracy and recall from the same one.

| Operating point | Accuracy | Recall | Specificity | Stretches flagged |
|---|---|---|---|---|
| Corridor-calibrated | 78.5% | 78.6% | 78.3% | 151 of 279 |
| Safety threshold, 0.2704 | 77.1% | 96.9% | 50.8% | 213 of 279 |

```mermaid
xychart-beta
    title "ROC-AUC on unseen years"
    x-axis ["Count", "LightGBM", "HistGB", "LogReg", "ExtraTrees", "MLP", "Ensemble"]
    y-axis "ROC-AUC" 0.5 --> 0.9
    bar [0.801, 0.830, 0.818, 0.842, 0.864, 0.872, 0.864]
```

### 20.2 Where it is weak

| Slice | N | ROC-AUC | Specificity |
|---|---|---|---|
| Clear weather | 128 | 0.9689 | 88.2% |
| Day | 164 | 0.8969 | 67.4% |
| Night | 115 | 0.7588 | 9.7% |
| Wet | 151 | 0.6857 | 5.8% |
| Corridor A | 103 | 0.6823 | 58.7% |
| Corridor B | 176 | 0.9385 | 90.5% |

The corridor rows use the corridor-calibrated threshold. The weather and time rows use one common threshold (0.37), where overall specificity is 52.5%. High recall on wet and night slices comes with very low specificity: the model flags almost every stretch there.

### 20.3 Budget optimizer on NH-544

| Budget | Optimizer | Flat-cost baseline | Same packages by crash count | Same, one segment per km (optimizer vs count) |
|---|---|---|---|---|
| ₹25L | 7.59 | 3.16 (+140%) | 5.53 (+37%) | 6.20 vs 5.53 (+12%) |
| ₹50L | 14.36 | 6.94 (+107%) | 9.87 (+45%) | 13.22 vs 11.58 (+14%) |
| ₹100L | 27.99 | 15.74 (+78%) | 23.75 (+18%) | 24.76 vs 20.37 (+22%) |

Figures are expected severe crashes prevented over 3 years, under the assumed CMFs.

---

## 21. Demo script

```mermaid
timeline
    title Two minute demo
    section Problem
        0 to 15 s : Rural deaths and blackspot delay
    section Officer
        15 to 40 s : Map and one stretch with drivers and honesty card
        40 to 65 s : Speed breaker blocked and safe substitute shown
        65 to 85 s : Budget slider and printable work order
    section Driver
        85 to 105 s : Simulated drive with voice warning
    section Trust
        105 to 120 s : Test score, weak slices and next step
```

Say "simulated" whenever the drive, FASTag times or incidents are simulated.

---

## 22. Glossary and references

| Term | Meaning |
|---|---|
| AADT | Annual average daily traffic |
| Blackspot | 500 m stretch meeting the MoRTH crash or death threshold |
| CBPE | Estimating performance without labels from predicted probabilities |
| CMF | Crash modification factor; 0.80 means 20% fewer crashes expected |
| CURE | Cumulative residual plot used to check a safety model |
| e-DAR | Electronic Detailed Accident Report |
| Empirical Bayes | Blending a site's record with the group average |
| SHAP | Per-feature contribution to a prediction |

**References**

- [MoRTH, Road Accidents in India 2025](https://morth.gov.in/backend/documents/uploaded/Road%20Accidents%20in%20India%202025.pdf)
- [The Week, rural road deaths in 2025](https://www.theweek.in/news/health/2026/12/16/7-in-10-road-deaths-happen-in-rural-indiaand-poor-roads-arent-the-only-reason.html)
- [Zenodo 16946653, accident data of selected Indian highways](https://zenodo.org/records/16946653)
- [IRC catalogue](https://irc.nic.in/WriteReadData/LINKS/Catalogue%20April,%2020257f8391e8-9170-46b8-a663-a620b2e409f3.pdf)
- [IRC:99-2018 text](https://law.resource.org/pub/in/bis/irc/irc.gov.in.099.2018.pdf)
- [PIB, 16 June 2023, delegation for short-term measures](https://www.pib.gov.in/PressReleasePage.aspx?PRID=1932884&reg=3&lang=2)
- [MoRTH circular, removal of speed breakers on NHs (title seen, text not read)](https://morth.gov.in/sites/default/files/comprehensive_compendium_circular/604.34-29.08.2016-%20Removal%20of%20Speed%20Breakers%20on%20NHs.pdf)
- [FHWA rumble strip safety](https://highways.dot.gov/safety/rwd/keep-vehicles-road/rumble-strips/safety)
- [Public listing of the hackathon](https://sahyadristartups.com/apply-now/road-safety-hackathon-2027/)

---

## 23. Build contracts

These are the exact formulas, request bodies, table and record shapes in commit `4de4b00`. A rebuild that follows them matches the current engine.

```mermaid
flowchart LR
    csv[("Clean crash CSV")] -->|"23.1"| feat["13 features"]
    feat -->|"23.2"| model["Model bundle"]
    model -->|"23.7"| rec["Stretch record"]
    req["Requests 23.3"] --> api["API"]
    rec --> api
    api --> db[("SQLite 23.4")]
    db -->|"23.5"| rec
    up["Uploaded CSV"] -->|"23.6"| api
    rec --> app["Flutter app"]
```

### 23.1 Feature formulas (per 1 km bin, past years only)

`n` = number of monitored past years. `s` = steps between a crash's year and the latest monitored year, counted over monitored years so that a missing year does not count.

| Name | Formula |
|---|---|
| `decay_w` | `exp(-s / 1.8)` |
| `sev_weight` | 4 fatal, 2 grievous, 1 other |
| `heavy_veh` | `Vehicle_Type_Involved_J_V1` is 5 or 6 |
| `bad_weather` | `Weather_Conditions_H` is not 1 |
| `decayed_sev_per_yr` | `sum(decay_w * sev_weight) / min(2.5, n)` |
| `persistence_ratio` | years with a crash / `n` |
| `mean_c`, `mean_s` | `max(0.25, mean(crashes / n))`, `max(0.12, mean(severe / n))` over the corridor's bins |
| `eb_crashes_per_yr` | `(crashes + 2 * mean_c) / (n + 2)` |
| `eb_severe_per_yr` | `(severe + 2 * mean_s) / (n + 2)` |
| `recent_vs_avg_ratio` | `(last_year_crashes + 0.3) / (crashes / n + 0.3)` |
| `pct_eb_crashes` | percentile rank of `eb_crashes_per_yr` within the corridor |
| `nbr1_eb_crashes` | (bin -1 + bin +1) / 2, missing = 0 |
| `nbr2_eb_crashes`, `nbr2_eb_severe` | (bins -2, -1, +1, +2) / 4, missing = 0 |
| `night_rate`, `fatigue_rate`, `heavy_veh_rate`, `bad_weather_rate` | share of the bin's crashes |

### 23.2 Snapshots, thresholds and repair

| Split | Corridor and km | Past years | Outcome year |
|---|---|---|---|
| Train | A, 150 to 252 | 2013, 2014 | 2015 |
| Train | B, 400 to 575 | 2015 | 2016 |
| Dev | A, 150 to 252 | 2013, 2014, 2015 | 2017 |
| Test | B, 400 to 575 | 2015, 2016 | 2017 |
| Test | A, 150 to 252 | 2013, 2014, 2015, 2017 | 2018 |

- Blend weights in code order (LightGBM, HistGB, ExtraTrees, LogReg, MLP): `[0.12, 0.10, 0.30, 0.18, 0.30]`.
- **Common threshold:** the value from 0.25 to 0.80 (56 steps) with the best Youden J on dev. Current value 0.37.
- **Safety threshold:** the 8th percentile of dev probabilities on high-risk stretches. Current value 0.2704.
- **Corridor-calibrated threshold:** `est = clip(0.85 * past_corridor_rate + 0.15 * dev_rate, 0.20, 0.80)`, then `t = quantile(p_corridor, 1 - est)`. It needs a batch of at least 10 stretches, else the common threshold applies. It uses no test labels.
- **Offline repair edit:** try `alpha` in 0, 0.03, 0.06, 0.10, 0.15 on dev.
- **Live scoring years:** A = 2013, 2014, 2015, 2017, 2018. B = 2015, 2016, 2017. NH-544 = 2022, 2023.

### 23.3 Request bodies

| Endpoint | Fields with defaults and limits |
|---|---|
| `POST /what-if` | `segment_id`, `intervention_ids: [str]` |
| `POST /budget/optimize` | `budget_lakhs = 50` (5 to 500) |
| `POST /ingest/incident` | `segment_id?`, `lat?`, `lon?`, `severity = "grievous"`, `hour = 22` (0 to 23), `weather = "rain"`, `vehicle_type = "heavy_truck"` |
| `POST /ingest/edar` | `edar_accident_id`, `lat`, `lon`, `severity_code = 1` (1 fatal, 2 grievous, 3 minor, 4 non-injury), `accident_hour = 22`, `weather_condition = "rain"`, `vehicle_class = "heavy_truck"` |
| `POST /wsp/patch` | `preset = "monsoon_night"`, `alpha = 0.45` (0.05 to 1.5) |
| `POST /enforcement/fastag-check` | `corridor_id?`, `travel_time_min = 14.0` (over 1, up to 300), `vehicle_class`, `vehicle_reg` |
| `POST /corridor/ingest-edar-csv` | `road_name`, `budget_lakhs = 25` (5 to 500), `csv_text` with columns `lat,lon,severity,hour,weather,vehicle_type` |

**Change to build:** remove the sample defaults from both incident endpoints. Today an empty body to `/ingest/edar` records a fatal crash.

| Preset | Feature contrast used by the patch |
|---|---|
| `monsoon_night` | night 1, bad_weather 1, fatigue 0.5 |
| `fatigue_truck` | fatigue 1, heavy 1, night 0.6 |
| `rural_feeder_surge` | eb_crashes 0.8, recent_vs_avg 1, night 0.6 |

### 23.4 Database

```sql
CREATE TABLE IF NOT EXISTS live_incidents (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  ts_utc         TEXT    NOT NULL,
  segment_id     TEXT    NOT NULL,
  lat            REAL,
  lon            REAL,
  severity       TEXT    NOT NULL,
  hour           INTEGER NOT NULL,
  weather        TEXT    NOT NULL,
  vehicle_type   TEXT    NOT NULL,
  is_night       INTEGER NOT NULL,
  is_severe      INTEGER NOT NULL,
  is_bad_weather INTEGER NOT NULL
);
```

The backend reads no environment variables.

### 23.5 Live rescoring after an incident

```text
is_severe      = severity in {fatal, grievous, serious}
is_night       = hour >= 19 or hour < 6
is_bad_weather = weather not in {clear, fine, dry}
is_fatigue     = 0 <= hour < 5
is_heavy       = vehicle_type contains "truck" or "heavy"

live_n, live_s, live_f = live crashes, severe, fatal on this stretch
prior_n       = max(1, stored hist_crashes)
eb_crashes    = (base_eb_crashes * 3 + live_n * 1.5) / 3
eb_severe     = (base_eb_severe  * 3 + live_s * 1.5) / 3
decayed_sev  += 2*live_f + (live_s - live_f) + 0.4*(live_n - live_s)
recent_vs_avg += 0.35 * live_n
each rate     = (base_rate * prior_n + live_count) / (prior_n + live_n)
emerging_spike = live_n > 0

baseline_severe_3yr = max(0.4, eb_severe * 3 * (0.6 + 0.8 * score / 100))
prevented           = baseline_severe_3yr * (1 - package_combined_cmf)
range               = prevented -20% to +20%
package_combined_cmf = max(0.35, product of chosen CMF values)
```

### 23.6 Scoring an uploaded corridor CSV

```text
eb_crashes  = (n + 2) / 3
eb_severe   = (s + 1) / 3
decayed_sev = 4*f + 2*(s - f) + 0.5*(n - s)
persistence = min(1, n / 3)
recent      = 1.25 if n >= 2 else 0.9
score       = ML probability * 100, then at least 72 if f >= 1     # no geometry term
rumble strips       always
solar lighting      if night_rate >= 0.40
W-beam barrier      if f >= 1 or heavy_rate >= 0.40
FASTag speed check  if score >= 60
baseline_severe_3yr = max(0.5, eb_severe * 3)
```

This path has no road geometry, so label its output "crash history only" in the app.

### 23.7 Stretch record

This record is the contract between the pipeline, the API and the app. The values below are from `NH544-KM-024.0`, shortened, with names and phone numbers replaced.

```json
{
  "segment_id": "NH544-KM-024.0",
  "nh_no": "NH-544",
  "corridor": "Chengapally-Coimbatore-Walayar (TN)",
  "km_bin_500m": 24.0,
  "lat": 10.96104,
  "lon": 77.028002,
  "design_speed_kmh": 70,
  "lanes": 2,
  "risk_tier": "CRITICAL",
  "composite_risk_score": 72.0,
  "ml_risk_prob": 0.7599,
  "speed_shock_score": 23.3,
  "curve_surprise_index": 3.9,
  "rural_feeder_count": 2,
  "hist_crashes": 8,
  "hist_fatal": 3,
  "hist_severe": 6,
  "night_rate": 0.5,
  "severity_floor_triggered": true,
  "emerging_spike": false,
  "root_causes": [{"source": "ML_TreeSHAP", "factor": "pct_eb_crashes", "impact": 0.7868}],
  "recommended_interventions": [{
    "id": "IRC_99_RUMBLE",
    "name": "Transverse Thermoplastic Rumble Strips (Approach Zone)",
    "irc_code": "IRC:99-2018",
    "cost_lakhs": 1.8,
    "cmf": 0.74,
    "mainline_allowed": true,
    "targets": ["overspeed", "fatigue", "rural_feeder"],
    "deployment_days": 7
  }],
  "recommended_ids": ["IRC_SP84_FEEDER_PKG", "IRC_99_RUMBLE", "IRC_35_SOLAR_LIT", "IRC_119_WBEAM"],
  "guardrails_blocked": [{"blocked_id": "UNSAFE_MAINLINE_BREAKER", "reason": "Speed breakers are blocked on the NH mainline."}],
  "village_transition_plan": {"applicable": true, "rural_feeders_detected": 2, "zone_300m": "Warning sign and amber blinker", "zone_200m": "Rumble strips and optical bars", "zone_100m": "Speed table on the side road only"},
  "package_cost_lakhs": 16.0,
  "package_combined_cmf": 0.35,
  "expected_crash_reduction_pct": 65.0,
  "baseline_severe_3yr": 6.28,
  "expected_severe_prevented_3yr": 4.08,
  "expected_severe_prevented_3yr_range": {"low": 3.26, "expected": 4.08, "high": 4.9},
  "roi_prevented_per_10l": 2.55,
  "honesty_card": {"confidence": "HIGH", "caveats": ["Verify night lighting during the site audit."]},
  "emergency_and_authority": {"nearest_toll_plaza": "Madukkarai", "nearest_toll_dist_km": 11.6, "contractor_name": "<name>", "helpline_patrol": "<phone>", "helpline_ambulance": "<phone>", "nearest_police_station": null, "nearest_hospitals": null},
  "morth_blackspot_meter": {"status": "NOTIFIED_BLACKSPOT", "severe_crashes_to_morth_threshold": 0, "action_note": "Meets the 500 m threshold."},
  "nhai_pd_sanction": {"within_direct_pd_limit": true, "within_25L_pd_authority": true, "applicable_circular": "NHAI Policy Circular 12.25/2022 (Para 6.1.1)", "pd_ceiling_lakhs": 25.0, "sanction_tier": "PD_DIRECT_SANCTION", "sanction_authority": "NHAI Project Director"}
}
```

The top level of `hotspots_diagnosed.json` holds `corridor`, `total_segments`, `critical_count`, `high_count`, `fastag_corridors`, `guardrail_audit`, `budget_benchmarks`, `hotspots` and `region_road_briefs`.

`NOTIFIED_BLACKSPOT` is today's code value; the rename to `MEETS_THRESHOLD` is specified in 12.10.
