-- =====================================================================
-- Smart Grid Shield - SQLite Database Schema & Seed Data
-- Database Name: smart_grid_shield.db
-- Note: com.smartgridshield.DatabaseHelper automatically executes this
-- initialization on first startup if the database file is not present.
-- =====================================================================

-- 1. Users / Operators Table
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    operator_id TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Low Tension (LT) Feeders Table
CREATE TABLE IF NOT EXISTS lt_feeders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    feeder_id TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    substation TEXT NOT NULL,
    voltage_rating TEXT NOT NULL,
    status TEXT NOT NULL, -- OPERATIONAL, TRIPPED, MAINTENANCE, FAULT
    current_load_kw REAL NOT NULL,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Virtual Breakers / Solid-State Relays (SSRs) Table
CREATE TABLE IF NOT EXISTS breakers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    breaker_id TEXT UNIQUE NOT NULL,
    feeder_id TEXT NOT NULL,
    state TEXT NOT NULL, -- CLOSED, OPEN, TRIPPED
    mode TEXT NOT NULL, -- AUTO_AI, MANUAL
    ssr_temperature_c REAL NOT NULL,
    response_time_ms REAL NOT NULL,
    FOREIGN KEY(feeder_id) REFERENCES lt_feeders(feeder_id)
);

-- 4. Fault Alerts & Incident Logs Table
CREATE TABLE IF NOT EXISTS alerts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    alert_code TEXT NOT NULL,
    severity TEXT NOT NULL, -- CRITICAL, WARNING, INFO
    feeder_id TEXT NOT NULL,
    pole_id TEXT NOT NULL,
    phase_affected TEXT NOT NULL,
    description TEXT NOT NULL,
    status TEXT NOT NULL, -- ACTIVE, ACKNOWLEDGED, RESOLVED
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Field Repair Work Orders Table
CREATE TABLE IF NOT EXISTS work_orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ticket_id TEXT UNIQUE NOT NULL,
    feeder_id TEXT NOT NULL,
    assigned_crew TEXT NOT NULL,
    location TEXT NOT NULL,
    priority TEXT NOT NULL, -- CRITICAL, HIGH, MEDIUM, LOW
    status TEXT NOT NULL, -- DISPATCHED, IN_PROGRESS, COMPLETED
    estimated_restoration TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Sensor Telemetry Table (Optional Time-Series Log)
CREATE TABLE IF NOT EXISTS telemetry (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pole_id TEXT NOT NULL,
    feeder_id TEXT NOT NULL,
    va REAL, vb REAL, vc REAL,
    ia REAL, ib REAL, ic REAL, in_curr REAL,
    thd REAL,
    tension_n REAL,
    accel_z REAL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================================
-- Default Demo Seed Data
-- =====================================================================

INSERT OR IGNORE INTO users (operator_id, name, role, password_hash)
VALUES ('OP-1042', 'Senior Grid Dispatcher', 'ADMIN', 'admin123');

INSERT OR IGNORE INTO lt_feeders (feeder_id, name, substation, voltage_rating, status, current_load_kw)
VALUES 
    ('LT-FDR-01', 'Feeder 1 - Green Park Sector 4', 'Substation North-02', '415V 3-Phase', 'OPERATIONAL', 142.5),
    ('LT-FDR-02', 'Feeder 2 - Industrial Layout', 'Substation North-02', '415V 3-Phase', 'TRIPPED', 0.0),
    ('LT-FDR-03', 'Feeder 3 - Residential Zone B', 'Substation East-05', '415V 3-Phase', 'OPERATIONAL', 88.2),
    ('LT-FDR-04', 'Feeder 4 - Disaster Shelter Line', 'Substation Central-01', '415V 3-Phase', 'OPERATIONAL', 210.0);

INSERT OR IGNORE INTO breakers (breaker_id, feeder_id, state, mode, ssr_temperature_c, response_time_ms)
VALUES 
    ('BRK-401', 'LT-FDR-01', 'CLOSED', 'AUTO_AI', 38.4, 12.1),
    ('BRK-402', 'LT-FDR-02', 'TRIPPED', 'AUTO_AI', 41.2, 11.8),
    ('BRK-403', 'LT-FDR-03', 'CLOSED', 'AUTO_AI', 35.0, 13.5),
    ('BRK-404', 'LT-FDR-04', 'CLOSED', 'MANUAL', 37.6, 12.8);

INSERT OR IGNORE INTO alerts (alert_code, severity, feeder_id, pole_id, phase_affected, description, status)
VALUES 
    ('ALT-9921', 'CRITICAL', 'LT-FDR-02', 'POL-109', 'Phase A (Red)', 'LT Conductor Break Detected by AI Signal Processing! SSR Auto-Tripped in 11.8ms.', 'ACTIVE'),
    ('ALT-9918', 'WARNING', 'LT-FDR-01', 'POL-104', 'Phase B (Yellow)', 'High THD Arcing Noise (> 9.2%) detected. Micro-fracture suspected.', 'ACKNOWLEDGED'),
    ('ALT-9905', 'INFO', 'LT-FDR-03', 'POL-212', 'Neutral', 'Minor Phase Imbalance 8.2%. Within acceptable tolerance.', 'RESOLVED');

INSERT OR IGNORE INTO work_orders (ticket_id, feeder_id, assigned_crew, location, priority, status, estimated_restoration)
VALUES 
    ('WO-7801', 'LT-FDR-02', 'Rapid Response Crew Delta', 'Pole #109, Industrial Area Road', 'HIGH', 'DISPATCHED', '45 Mins'),
    ('WO-7798', 'LT-FDR-01', 'Maintenance Team Alpha', 'Pole #104, Green Park Road', 'MEDIUM', 'IN_PROGRESS', '2 Hours');
