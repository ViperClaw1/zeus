#!/usr/bin/env bash
# Daily backup (runbook backup-restore, ADR-0008): Postgres (pg_dump -Fc) and SteVe's
# MariaDB → gpg (AES256, symmetric) → S3 bucket in Kazakhstan, off this server.
# Kept 14 days in S3; the latest pair also stays here in backups/. Success writes
# metrics/backup.prom (node_exporter textfile) for the "no backup for 26 h" alert.
#
# cron (deploy user, server clock in UTC): 0 22 * * * bash /srv/zeus/backup.sh >> /srv/zeus/backups/backup.log 2>&1
#   22:00 UTC = 03:00 Asia/Almaty.
# Needs in .env: BACKUP_S3_ENDPOINT, BACKUP_S3_BUCKET, BACKUP_S3_ACCESS_KEY, BACKUP_S3_SECRET_KEY,
#   BACKUP_PASSPHRASE; optional BACKUP_S3_REGION, BACKUP_KEEP_DAYS (14).
set -euo pipefail

DIR=${ZEUS_DIR:-$(cd "$(dirname "$0")" && pwd)}
ENV_FILE=${ENV_FILE:-$DIR/.env}
read -ra COMPOSE <<<"${COMPOSE:-docker compose -f $DIR/compose.yml}"
RCLONE_IMAGE=rclone/rclone:1.68

# .env is a docker env file, not shell: read single values, never `source` it.
val() { grep -m1 "^$1=" "$ENV_FILE" | cut -d= -f2- || true; }
need() { local v; v=$(val "$1"); [ -n "$v" ] || { echo "backup: $1 is not set in $ENV_FILE" >&2; exit 1; }; printf %s "$v"; }

PG_USER=$(need POSTGRES_USER)
PG_DB=$(need POSTGRES_DB)
BUCKET=$(need BACKUP_S3_BUCKET)
KEEP_DAYS=$(val BACKUP_KEEP_DAYS); KEEP_DAYS=${KEEP_DAYS:-14}
# For rclone in its container: passed by name (-e VAR), so secrets never show in `ps`.
export RCLONE_CONFIG_BK_TYPE=s3 RCLONE_CONFIG_BK_PROVIDER=Other
RCLONE_CONFIG_BK_ENDPOINT=$(need BACKUP_S3_ENDPOINT)
RCLONE_CONFIG_BK_ACCESS_KEY_ID=$(need BACKUP_S3_ACCESS_KEY)
RCLONE_CONFIG_BK_SECRET_ACCESS_KEY=$(need BACKUP_S3_SECRET_KEY)
RCLONE_CONFIG_BK_REGION=$(val BACKUP_S3_REGION); RCLONE_CONFIG_BK_REGION=${RCLONE_CONFIG_BK_REGION:-us-east-1}
export RCLONE_CONFIG_BK_ENDPOINT RCLONE_CONFIG_BK_ACCESS_KEY_ID RCLONE_CONFIG_BK_SECRET_ACCESS_KEY RCLONE_CONFIG_BK_REGION
PASSPHRASE=$(need BACKUP_PASSPHRASE)

OUT=$DIR/backups
mkdir -p "$OUT" "$DIR/metrics"
exec 9>"$OUT/.lock"
flock -n 9 || { echo "backup: another run is in progress" >&2; exit 1; }

# Folder name: the date (cron), or a label such as pre-deploy-<tag> from deploy.yml.
DAY=${1:-$(TZ=Asia/Almaty date +%F)}
[[ $DAY =~ ^[A-Za-z0-9._-]+$ ]] || { echo "backup: bad label '$DAY'" >&2; exit 1; }
TMP=$(mktemp -d "$OUT/tmp.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
log() { echo "$(date -u +%FT%TZ) backup $*"; }

encrypt() { gpg --batch --yes --quiet --symmetric --cipher-algo AES256 --passphrase-fd 3 -o "$1" 3<<<"$PASSPHRASE"; }

log "postgres $PG_DB"
"${COMPOSE[@]}" exec -T postgres pg_dump -U "$PG_USER" -Fc "$PG_DB" | encrypt "$TMP/postgres.dump.gpg"
log "stevedb"
# The container already has MARIADB_PASSWORD from .env; it does not cross the host command line.
"${COMPOSE[@]}" exec -T steve-db sh -c \
  'MYSQL_PWD="$MARIADB_PASSWORD" exec mariadb-dump -u steve --single-transaction --routines --triggers stevedb' |
  gzip | encrypt "$TMP/stevedb.sql.gz.gpg"

rclone() {
  docker run --rm -v "$TMP:/data:ro" \
    -e RCLONE_CONFIG_BK_TYPE -e RCLONE_CONFIG_BK_PROVIDER -e RCLONE_CONFIG_BK_ENDPOINT -e RCLONE_CONFIG_BK_REGION \
    -e RCLONE_CONFIG_BK_ACCESS_KEY_ID -e RCLONE_CONFIG_BK_SECRET_ACCESS_KEY \
    "$RCLONE_IMAGE" "$@"
}
log "upload → $BUCKET/backups/$DAY/"
rclone copy /data "bk:$BUCKET/backups/$DAY/" --s3-no-check-bucket
log "drop copies older than $KEEP_DAYS days"
rclone delete "bk:$BUCKET/backups/" --min-age "${KEEP_DAYS}d"
rclone rmdirs "bk:$BUCKET/backups/" --leave-root

rm -f "$OUT"/*.gpg
mv "$TMP"/*.gpg "$OUT/"
BYTES=$(cat "$OUT"/*.gpg | wc -c)
cat >"$DIR/metrics/backup.prom.tmp" <<EOF
# HELP zeus_backup_last_success_timestamp_seconds Last successful backup upload.
# TYPE zeus_backup_last_success_timestamp_seconds gauge
zeus_backup_last_success_timestamp_seconds $(date +%s)
# HELP zeus_backup_size_bytes Size of the last backup (encrypted).
# TYPE zeus_backup_size_bytes gauge
zeus_backup_size_bytes $BYTES
EOF
mv "$DIR/metrics/backup.prom.tmp" "$DIR/metrics/backup.prom"
log "ok, $BYTES bytes"
