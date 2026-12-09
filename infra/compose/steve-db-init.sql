-- Runs once on a fresh steve-db volume (docker-entrypoint-initdb.d).
-- Read-only user for the CSMS adapter (ADR-0005): it never writes to SteVe's database.
-- SteVe creates its tables later (Flyway); the grant covers them by schema.
CREATE USER IF NOT EXISTS 'csms_ro'@'%' IDENTIFIED BY 'csms_ro';
GRANT SELECT ON stevedb.* TO 'csms_ro'@'%';
