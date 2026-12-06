-- Database schema for the QR Code Device Tracking System.
-- Derived from the queries in app.py. Create the tables on a fresh PostgreSQL database with:
--   psql "$DB_URL" -f schema.sql

-- Registered lab users. Only e-mails listed here can check in/out of a device.
CREATE TABLE IF NOT EXISTS users (
    id    SERIAL PRIMARY KEY,
    email TEXT NOT NULL UNIQUE
);

-- Lab devices. device_id is the number encoded in each device's QR code (/cihaz/<device_id>).
CREATE TABLE IF NOT EXISTS devices (
    device_id   INTEGER PRIMARY KEY,
    device_name TEXT NOT NULL
);

-- One row per usage session. usage_end IS NULL means the device is currently in use.
CREATE TABLE IF NOT EXISTS device_tracking (
    id          SERIAL PRIMARY KEY,
    user_id     INTEGER NOT NULL REFERENCES users (id),
    device_id   INTEGER NOT NULL,
    email       TEXT NOT NULL,
    usage_start TIMESTAMP NOT NULL,
    usage_end   TIMESTAMP
);

-- Speeds up the "is someone currently using this device?" lookup.
CREATE INDEX IF NOT EXISTS idx_device_tracking_active
    ON device_tracking (device_id) WHERE usage_end IS NULL;

-- The app has no screen for adding users or devices; add them with SQL, for example:
-- INSERT INTO users (email) VALUES ('researcher@example.com');
-- INSERT INTO devices (device_id, device_name) VALUES (1, 'Centrifuge'), (2, 'Spectrophotometer');
