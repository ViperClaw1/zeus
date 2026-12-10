# Runs once on a fresh steve-db volume (docker-entrypoint-initdb.d), against the
# entrypoint's temporary server (socket only, root password already set).
# Read-only user for the CSMS adapter (ADR-0005): it never writes to SteVe's database.
# SteVe creates its tables later (Flyway); the grant covers them by schema.
# Password: CSMS_RO_PASSWORD (prod, /srv/zeus/.env); dev/CI fall back to csms_ro.
mariadb --protocol=socket -uroot -p"$MARIADB_ROOT_PASSWORD" <<SQL
CREATE USER IF NOT EXISTS 'csms_ro'@'%' IDENTIFIED BY '${CSMS_RO_PASSWORD:-csms_ro}';
GRANT SELECT ON stevedb.* TO 'csms_ro'@'%';
SQL
