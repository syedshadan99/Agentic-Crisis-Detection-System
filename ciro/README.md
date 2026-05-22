# CIRO — Crisis Intelligence & Response Orchestrator
### Pakistan National Emergency Response AI System
#### Antigravity Hackathon Submission

---

## 🚀 Quick Start (2 Steps)

### Step 1 — Start the Backend
```bash
# Navigate to the backend folder
cd ciro/backend

# Option A: Double-click start_backend.bat   (Windows)
# Option B: Run manually
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000

# Verify: Open http://localhost:8000/docs in browser
```

### Step 2 — Run the Flutter App

**Android Emulator (Android Studio):**
```bash
cd ciro/flutter_app
flutter run -d emulator-5554    # or your emulator name
```

**Chrome / Web:**
```bash
cd ciro/flutter_app
flutter run -d chrome
```

---

## 🏗️ Project Structure

```
ciro/
├── backend/                    ← FastAPI signal server (Python)
│   ├── main.py                 ← Server entrypoint (port 8000)
│   ├── start_backend.bat       ← One-click startup for Windows
│   ├── requirements.txt        ← Python dependencies
│   ├── routers/                ← API route handlers
│   │   ├── signals.py          ← GET /api/signals/* (social, weather, traffic)
│   │   ├── crisis.py           ← POST/GET /api/crisis/*
│   │   ├── units.py            ← GET /api/units/available, POST /dispatch
│   │   ├── simulation.py       ← POST /api/simulation/trigger, /reset, /seed-phase3
│   │   └── dispatch.py         ← GET /api/dispatch/tickets
│   ├── services/
│   │   ├── firebase_service.py ← Firebase Admin SDK (with fallback mock)
│   │   ├── signal_generator.py ← Crisis signal generation engine
│   │   ├── scenario_loader.py  ← Loads scenario JSON files
│   │   └── crisis_escalation_engine.py
│   ├── models/                 ← Pydantic models
│   ├── scenarios/              ← 7 crisis scenario JSON files
│   └── firebase_config/
│       └── serviceAccountKey.json  ← Firebase Admin credentials
│
├── flutter_app/                ← Flutter mobile + web app
│   ├── lib/
│   │   ├── main.dart           ← App entry, Firebase init, ProviderScope
│   │   ├── firebase_options.dart ← Multi-platform Firebase config
│   │   ├── core/
│   │   │   ├── constants.dart  ← Platform-aware API URL + Firebase paths
│   │   │   └── theme.dart      ← App theme
│   │   ├── models/             ← CrisisModel, UnitModel, AlertModel
│   │   ├── providers/          ← Riverpod providers (Firebase streams + API)
│   │   ├── services/
│   │   │   ├── firebase_service.dart ← Firebase RTD streams
│   │   │   └── api_service.dart      ← FastAPI HTTP client
│   │   └── screens/            ← 7 screens
│   │       ├── splash_screen.dart
│   │       ├── dashboard_screen.dart ← Main HQ with scenario trigger
│   │       ├── crisis_detail_screen.dart
│   │       ├── map_screen.dart
│   │       ├── unit_tracker_screen.dart
│   │       ├── alert_feed_screen.dart
│   │       └── agent_logs_screen.dart
│   ├── android/                ← Android config (internet permissions)
│   └── web/                    ← Web config (Firebase JS SDK)
│
└── antigravity/                ← Agent prompt definitions
    ├── agent_1_sentinel_prompt.md
    ├── agent_2_analyst_prompt.md
    ├── agent_3_commander_prompt.md
    ├── agent_4_dispatcher_prompt.md
    ├── manager_orchestration.md
    └── tool_definitions.json
```

---

## 🌐 API Endpoints (Backend)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Server status |
| GET | `/docs` | Interactive Swagger UI |
| GET | `/api/simulation/scenarios` | List 7 crisis scenarios |
| POST | `/api/simulation/trigger/{id}` | Activate a crisis scenario |
| POST | `/api/simulation/seed-phase3` | Seed complete demo data to Firebase |
| POST | `/api/simulation/reset` | Reset to monitoring baseline |
| GET | `/api/signals/all` | All signals (social + weather + traffic) |
| GET | `/api/signals/social` | Social media mock signals |
| GET | `/api/signals/weather` | Weather alerts (real Open-Meteo + mock) |
| GET | `/api/signals/traffic` | Traffic data |
| GET | `/api/crisis/active` | Active crises from Firebase |
| POST | `/api/crisis/inject` | Manually inject a crisis |
| GET | `/api/units/available` | 5 rescue units with status |
| POST | `/api/units/dispatch` | Dispatch a unit |
| GET | `/api/dispatch/tickets` | Dispatch tickets from Firebase |

---

## 🤖 AI Agent Pipeline (Antigravity)

The system uses **4 sequential AI agents** powered by Google Antigravity:

```
Signal Injected → SENTINEL → ANALYST → COMMANDER → DISPATCHER
                 (Detect)   (Score)   (Plan)      (Execute)
```

1. **Sentinel Agent** — Ingests signals, resolves Roman Urdu location references, detects anomaly clusters
2. **Analyst Agent** — Scores crisis severity (5-dimension model), estimates casualties, predicts T+15/T+30/T+60 timeline
3. **Commander Agent** — Generates response plan, selects Rescue 1122 units, creates authority notifications
4. **Dispatcher Agent** — Executes via Firebase: dispatches units, broadcasts trilingual alerts (English/Urdu/Roman Urdu)

**Manager** — Orchestrates the full pipeline, autonomous monitoring every 90 seconds.

---

## 📱 Flutter App Features

- **Dashboard** — Live crisis feed, unit status grid, system mode indicator, scenario trigger FAB
- **Crisis Detail** — Full crisis profile with severity, impact assessment, prediction timeline, agent reasoning
- **Live Map** — Google Maps with unit positions and crisis markers
- **Unit Tracker** — Real-time Rescue 1122 (4 teams) + PDMA status
- **Alert Feed** — Emergency broadcasts in English + Urdu with acknowledge
- **Agent Logs** — Live log stream of all 4 agents, filterable by agent name

---

## 🔧 Platform URL Auto-Detection

| Platform | API URL | Reason |
|----------|---------|--------|
| Android Emulator | `http://10.0.2.2:8000` | Android emulator loopback |
| Chrome / Web | `http://localhost:8000` | Standard localhost |

Handled automatically in `constants.dart` using `kIsWeb` — no manual config needed.

---

## 🎬 Demo Flow

1. Start backend: `cd ciro/backend && start_backend.bat`
2. Launch app: `flutter run -d chrome` or `flutter run -d emulator-5554`
3. Dashboard shows "All Clear — Monitoring"
4. Tap **TRIGGER** button → Select scenario **"Urban Flood — G-10 Islamabad"**
5. OR tap **SEED DEMO DATA (PHASE 3)** for instant full Firebase data
6. Dashboard live-updates showing active crisis from Firebase Realtime DB
7. Agent Logs screen shows Sentinel → Analyst → Commander → Dispatcher pipeline
8. Units screen shows dispatched Rescue 1122 teams with ETA
9. Alerts screen shows trilingual emergency broadcasts

---

## 📋 Crisis Scenarios

| ID | Scenario | Severity |
|----|----------|----------|
| `urban_flood_g10` | Urban Flood — G-10 Islamabad | HIGH |
| `road_accident_m2` | Multi-Vehicle Accident — M-2 Motorway | CRITICAL |
| `earthquake_rawalpindi` | Earthquake — Rawalpindi 5.8M | CRITICAL |
| `heatwave_lahore` | Extreme Heatwave — Lahore | CRITICAL |
| `hospital_overload` | Hospital Capacity Crisis — PIMS | HIGH |
| `power_failure_i8` | Infrastructure Failure — I-8 Grid | MEDIUM |
| `landslide_murree` | Landslide — Murree-Islamabad Road | HIGH |

---

## 🔥 Firebase

- **Project**: `agentic-crisis-detection`
- **Database**: `https://agentic-crisis-detection-default-rtdb.firebaseio.com`
- Backend writes via Admin SDK (serviceAccountKey.json included)
- Flutter reads via `firebase_database` streams (Riverpod)
- Real-time data flow: Backend → Firebase RTD → Flutter Streams → UI

---

*Built for the Antigravity Hackathon — Google Gemini + FastAPI + Flutter + Firebase*
