# LT Lines – Smart Grid Shield

> **Problem Statement:** Software other than a circuit breaker that can be used to detect and turn off LT (Low Tension) lines when the line breaks.  
> **Theme:** Disaster Management (Smart India Hackathon)  
> **Core Architecture:** Autonomous Java 17 Backend • SQLite JDBC Data Layer • Real-Time Waveform & Anomaly Detection Engine • Responsive Web Control Center

---

## Table of Contents
1. [Project Overview & Problem Statement](#1-project-overview--problem-statement)
2. [Objectives & Key Features](#2-objectives--key-features)
3. [System Architecture](#3-system-architecture)
4. [Technologies Used](#4-technologies-used)
5. [AI & Detection Logic](#5-ai--detection-logic)
6. [Project Folder Structure](#6-project-folder-structure)
7. [Prerequisites](#7-prerequisites)
8. [Installation & Setup](#8-installation--setup)
9. [How to Start the Project on Windows](#9-how-to-start-the-project-on-windows)
10. [Accessing the Application](#10-accessing-the-application)
11. [Main API Endpoints](#11-main-api-endpoints)
12. [Database Setup & Schema](#12-database-setup--schema)
13. [Troubleshooting](#13-troubleshooting)
14. [Known Limitations & Distinctions](#14-known-limitations--distinctions)

---

## 1. Project Overview & Problem Statement

### The Problem
In conventional power distribution networks across India (Distribution Companies / DISCOMs), conventional thermal-magnetic circuit breakers (MCBs/MCCBs) and air circuit breakers (ACBs) only trip when electrical current exceeds calibrated overcurrent thresholds ($63\text{A}$, $100\text{A}$, $200\text{A}$).

When a Low Tension ($230\text{V} / 415\text{V}$) overhead conductor snaps during cyclones, monsoons, vehicular accidents, or tree-fall incidents:
- If the snapped live conductor hangs in mid-air or falls onto high-resistance earth surfaces (dry soil, asphalt, concrete), earth fault resistance ($R_g > 100\ \Omega$) restricts the fault current:
  $$I_f = \frac{V_{ph}}{R_g} \approx \frac{230\text{V}}{100\ \Omega} = 2.3\text{A}$$
- Because $2.3\text{A} \ll 100\text{A}$, **conventional circuit breakers will never trip**.
- The fallen or dangling wire remains fully energized, creating a severe electrocution hazard for pedestrians, livestock, and first responders.

### The Solution: Smart Grid Shield
**Smart Grid Shield** introduces software-driven fault detection and sub-cycle semiconductor isolation. Instead of relying purely on overcurrent thresholds, the software evaluates multi-parameter electrical signatures (zero-sequence current, high-frequency harmonic arcing distortion, end-of-line differential voltage collapse) and mechanical strain telemetry to identify conductor detachment in sub-cycle time ($<20\text{ms}$) and trigger Solid-State Relays (SSRs).

---

## 2. Objectives & Key Features

- **Sub-Cycle Anomaly Detection:** Detects conductor breaks through multi-feature weighted signal processing without relying on overcurrent trip mechanisms.
- **Virtual Breaker & Fast Semiconductor Actuation:** Simulates sub-cycle Solid-State Relay (SSR) trip actuation ($\sim 11.8\text{ms}$) to isolate faulted lines before physical ground impact.
- **Interactive Control Center:** Web-based control dashboard featuring grid telemetry, live $50\text{Hz}$ waveforms, GIS sector layout, alert dispatching, and field repair management.
- **Bi-Directional State Consistency:** Status changes (trips, manual isolations, repairs, and power restorations) propagate synchronously between backend storage and the frontend UI.
- **Incident Reporting:** On-demand generation and streaming of utility infrastructure audit reports in CSV format.

---

## 3. System Architecture

```
  +-------------------------------------------------------------------------+
  |                        Edge Pole IoT Sensor Layer                       |
  |   (Phase Voltages Va/Vb/Vc, Currents Ia/Ib/Ic/In, THD, MEMS Strain/Acc) |
  +------------------------------------+------------------------------------+
                                       |
                                       | Telemetry JSON Stream / HTTP POST
                                       v
  +-------------------------------------------------------------------------+
  |              Java 17 HTTP Server & REST API (Port 8000)                |
  |                com.smartgridshield.Server (Multi-Threaded)              |
  +--------------------+-------------------------------+--------------------+
                       |                               |
                       v                               v
  +-----------------------------------+  +----------------------------------+
  |   Java AI Detection Engine        |  |   SQLite Database (JDBC)         |
  |   com.smartgridshield.AIEngine    |  |   smart_grid_shield.db           |
  |   - Zero-Sequence Current (I0)    |  |   - Users & Auth                 |
  |   - Phase Imbalance Ratio         |  |   - LT Feeders & Breakers        |
  |   - Spectral Arcing THD (>12%)    |  |   - Active & Historical Alerts   |
  |   - Mechanical MEMS Strain (<400N)|  |   - Work Orders & Dispatches     |
  +--------------------+--------------+  +-----------------+----------------+
                       |                                   |
                       +-----------------+-----------------+
                                         |
                                         v
  +-------------------------------------------------------------------------+
  |                     Web Frontend Control Center (app/)                 |
  |    Dashboard | Live Monitoring | GIS Map | Alerts | Repairs | Analytics  |
  +-------------------------------------------------------------------------+
```

---

## 4. Technologies Used

- **Backend Runtime:** Java 17 LTS (uses `com.sun.net.httpserver.HttpServer` with custom thread pool executor).
- **Database & Persistence:** SQLite 3 via `org.xerial:sqlite-jdbc` (v3.45.1.0) with `slf4j-api` and `slf4j-simple`.
- **JSON Processing:** Lightweight pure-Java JSON serialization and parsing engine (`JsonUtils.java`).
- **Frontend Presentation:** HTML5, CSS3, Tailwind CSS (CDN), Material Symbols, Vanilla JavaScript (`app-actions.js`, `report.js`).
- **Operating Scripts:** Windows batch scripts (`START_DEMO.bat`, `STOP_DEMO.bat`).

---

## 5. AI & Detection Logic

The detection engine is implemented in Java ([`src/com/smartgridshield/AIEngine.java`](src/com/smartgridshield/AIEngine.java)) and models the following electrical and physical criteria:

### 1. Zero-Sequence Residual Current ($I_0$)
Calculates vector summation across the 3-phase conductors and neutral:
$$\vec{I_0} = \vec{I_a} + \vec{I_b} + \vec{I_c} + \vec{I_n}$$
$$\text{Re}(I_0) = I_a + I_b \cos\left(\frac{2\pi}{3}\right) + I_c \cos\left(\frac{4\pi}{3}\right)$$
$$\text{Im}(I_0) = I_b \sin\left(\frac{2\pi}{3}\right) + I_c \sin\left(\frac{4\pi}{3}\right)$$
$$|I_0| = \sqrt{\text{Re}(I_0)^2 + \text{Im}(I_0)^2}$$

### 2. Voltage Phase Imbalance Ratio
$$\text{Imbalance}\% = \frac{\max(|V_a - V_{\text{avg}}|, |V_b - V_{\text{avg}}|, |V_c - V_{\text{avg}}|)}{V_{\text{avg}}} \times 100$$

### 3. High-Frequency Arcing Spectral Noise ($THD$)
When a line conductor severs, micro-arcing occurs at the fracture gap prior to full detachment, generating high-frequency harmonic distortion ($THD > 12\%$).

### 4. MEMS Strain & Mechanical Jerk
Monitors conductor mechanical tension ($< 400\text{N}$) and multi-axis accelerometer deviation ($|a_z - 9.8\text{m/s}^2| > 3.5\text{m/s}^2$) representing the physical snap of an overhead cable.

### 5. Composite Probability Score
$$S = w_1 S_{\text{drop}} + w_2 S_{I_0} + w_3 S_{THD} + w_4 S_{\text{mems}} + w_5 S_{\Delta V}$$
Weights:
- Phase Drop ($w_1 = 0.25$)
- Zero Sequence ($w_2 = 0.25$)
- Arcing THD ($w_3 = 0.20$)
- MEMS Strain ($w_4 = 0.15$)
- Differential Voltage ($w_5 = 0.15$)

When the weighted probability score $S \ge 0.65$, a line break is confirmed, triggering an emergency trip signal in approximately **$12.4\text{ms}$ to $14.8\text{ms}$**.

---

## 6. Project Folder Structure

```
smart_grid_shield_app/
├── .gitignore                    # Git exclusion rules (compiled binaries, DB, OS files)
├── LICENSE                       # Open-source MIT License
├── README.md                     # Comprehensive project documentation
├── schema.sql                    # Database DDL schema and initial seed data
├── START_DEMO.bat                # Windows one-click launcher for the Java backend & browser
├── STOP_DEMO.bat                 # Clean server shutdown script for port 8000
│
├── src/                          # Java backend source code
│   └── com/smartgridshield/
│       ├── Server.java           # Multi-threaded HTTP server & REST API controller
│       ├── DatabaseHelper.java   # SQLite JDBC integration, CRUD operations, auto-init
│       ├── AIEngine.java         # Mathematical ensemble signal processing & waveform logic
│       └── JsonUtils.java        # Zero-dependency JSON serializer and parser
│
├── lib/                          # Java runtime dependencies (pre-packaged JARs)
│   ├── sqlite-jdbc.jar           # SQLite JDBC driver (v3.45.1.0)
│   ├── slf4j-api.jar             # SLF4J logging interface
│   └── slf4j-simple.jar          # SLF4J runtime logging implementation
│
├── app/                          # Web UI application
│   ├── index.html                # Entry point redirecting to login.html
│   ├── login.html                # Operator authentication screen
│   ├── dashboard.html            # Main system dashboard & overview
│   ├── monitoring.html           # Live AC waveform telemetry monitor
│   ├── map.html                  # GIS grid map & fault sector visualizer
│   ├── alerts.html               # Alert management and incident triage
│   ├── breaker.html              # Virtual breaker SSR panel
│   ├── repairs.html              # Work order management and power restoration
│   ├── analytics.html            # Reliability metrics (SAIFI/SAIDI)
│   ├── ai-detection.html         # Neural signal & harmonic distortion analyzer
│   ├── app-actions.js            # Frontend action handler (modals, APIs, toasts)
│   └── report.js                 # Client CSV report generation utility
│
├── ai_engine.py                  # Legacy reference implementation (Python prototype)
├── init_db.py                    # Legacy database script (Python prototype)
└── server.py                     # Legacy HTTP server (Python prototype)
```

---

## 7. Prerequisites

- **Operating System:** Windows 10/11, Linux, or macOS.
- **Java Development Kit (JDK):** **Java 17 LTS or higher** (`javac` and `java` available on system PATH).
- **Web Browser:** Google Chrome, Microsoft Edge, Mozilla Firefox, or Safari.
- **Network Access:** Required on first UI load to fetch Tailwind CSS and Material Symbols font from Google CDN (or load cached).

To verify Java installation, run in your terminal:
```bash
java -version
javac -version
```

---

## 8. Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/<your-username>/smart-grid-shield.git
   cd smart-grid-shield
   ```
2. **Compile the Java sources:**
   ```bash
   # Windows Command Prompt / PowerShell
   javac -cp "lib/*" -d bin src/com/smartgridshield/*.java

   # Linux / macOS
   javac -cp "lib/*" -d bin src/com/smartgridshield/*.java
   ```

---

## 9. How to Start the Project on Windows

### Quick Start (Recommended)
Double-click **`START_DEMO.bat`** in the project root.

The launcher script will automatically:
1. Verify if port `8000` is already in use.
2. Compile classes into `bin/` if not present.
3. Start the Java backend server in a dedicated terminal window.
4. Open your default web browser directly to `http://localhost:8000/login.html`.

### Manual Startup
Alternatively, run from any terminal:
```bash
java -cp "bin;lib/*" com.smartgridshield.Server
```
*(On Linux/macOS, use colon separator: `java -cp "bin:lib/*" com.smartgridshield.Server`)*

### Stopping the Server
Double-click **`STOP_DEMO.bat`** (or close the terminal window running the Java server).

---

## 10. Accessing the Application

- **Login URL:** [`http://localhost:8000/login.html`](http://localhost:8000/login.html)
- **Demo Operator ID:** `OP-1042` (or click **Authenticate**)
- **Default Password:** `admin123`

### Demo Walkthrough Workflow:
1. **Dashboard:** View grid status and click **Sync Data** to refresh telemetry.
2. **Monitoring:** View the simulated $50\text{Hz}$ waveforms and faulted line `L-2901-LT`. Click **Isolate** to open the virtual SSR.
3. **Map:** Observe the fault marker on Sector 4. Click **Isolate Sector (Virtual Breaker)**.
4. **Alerts:** Observe active alerts and view the logged isolation event.
5. **Repairs:** View work orders. Assign a field unit, click **Mark Repair Completed**, then click **Restore Power** to bring the sector back to healthy operational status.
6. **Export Report:** Click **Export Report** to download an audit CSV file (`smart_grid_shield_report.csv`).

---

## 11. Main API Endpoints

All APIs communicate over HTTP using JSON (or CSV for reports):

| Endpoint | Method | Description |
| :--- | :---: | :--- |
| `/api/auth/login` | `POST` | Authenticates operator credentials and returns session token. |
| `/api/grid/status` | `GET` | Returns count of operational/tripped feeders, active alerts, and grid health score. |
| `/api/feeders` | `GET` | Lists all distribution feeders with load ratings and statuses. |
| `/api/breakers` | `GET` | Returns virtual breaker states (`CLOSED`, `TRIPPED`), modes, and response times. |
| `/api/breaker/trip` | `POST` | Manually trips or resets a feeder Solid-State Relay. |
| `/api/alerts` | `GET` | Fetches active and historical alert events. |
| `/api/monitoring/telemetry` | `GET` | Returns 3-phase telemetry metrics ($V, I, f, THD$) and synthetic 50Hz sine waveform points. |
| `/api/ai/predict` | `POST` | Evaluates telemetry against the ensemble algorithm and flags conductor breaks. |
| `/api/sync-data` | `POST` | Simulates telemetry polling and synchronization across monitored lines. |
| `/api/lines/isolate` | `POST` | Isolates a faulted line and marks risk status as safe. |
| `/api/sectors/isolate` | `POST` | Isolates an entire geographic sector and logs safety events. |
| `/api/work-orders` | `GET` / `POST` | Lists or creates maintenance and repair dispatch tickets. |
| `/api/work-orders/assign` | `POST` | Assigns an available engineering crew to a ticket. |
| `/api/work-orders/complete` | `POST` | Marks work order as resolved, readying the grid for power restoration. |
| `/api/work-orders/restore-power`| `POST` | Re-energizes the isolated line/sector and restores grid health. |
| `/api/export-report` | `GET` | Streams a complete infrastructure status and incident report as a CSV download. |

---

## 12. Database Setup & Schema

- **Database Engine:** Embedded SQLite (`smart_grid_shield.db`).
- **Zero-Config Initialization:** `DatabaseHelper.java` automatically creates all required tables (`users`, `lt_feeders`, `breakers`, `alerts`, `work_orders`, `telemetry`) and seeds default demo records on first startup if the file does not exist.
- **Schema Reference:** Review [`schema.sql`](schema.sql) for the exact SQLite DDL and seed queries.

---

## 13. Troubleshooting

- **`Port 8000 already in use`:**  
  Run `STOP_DEMO.bat` to terminate any hanging process on port 8000, or kill the process manually:
  ```cmd
  for /f "tokens=5" %a in ('netstat -aon ^| findstr :8000') do taskkill /F /PID %a
  ```
- **`NoClassDefFoundError: org/slf4j/LoggerFactory`:**  
  Ensure both `slf4j-api.jar` and `slf4j-simple.jar` are present in `lib/` and that the `-cp "bin;lib/*"` wildcard classpath syntax is used.
- **Java compilation errors:**  
  Verify that you are using Java 17 or later (`javac -version`). Older JDKs (Java 8 or 11) do not support the multiline text block syntax used in `DatabaseHelper.java`.

---

## 14. Known Limitations & Distinctions

- **Demonstration Software:** This project is a software-level hackathon architecture prototype. High-voltage hardware actuation (physical semiconductor relays, physical MEMS strain gauges, optical CTs) is software-simulated via REST telemetry packets.
- **Database Scope:** The current implementation uses embedded SQLite suitable for single-node demonstration and edge substation nodes. Enterprise production scaling across state-wide DISCOMs would typically utilize PostgreSQL/TimescaleDB with an MQTT telemetry broker.
- **External CDN Dependency:** Frontend styling uses Tailwind CSS and Material Symbols loaded via public CDN links; an active internet connection is recommended for initial browser font and icon caching.
- **Legacy Files:** The repository retains `server.py`, `ai_engine.py`, and `init_db.py` for architectural reference from the original Python prototyping phase. The active, production demo server runs entirely on Java 17.

---

## License
This project is open-source and available under the terms of the [MIT License](LICENSE).
