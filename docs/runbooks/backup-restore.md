# Runbook: бэкапы и восстановление

- Ежедневно 03:00 Asia/Almaty скрипт `infra/backup/backup.sh` (на сервере `/srv/zeus/backup.sh`, кладёт деплой) снимает:
  - Postgres — `pg_dump -Fc`;
  - базу SteVe (MariaDB) — `mariadb-dump`, gzip.

  Оба файла шифруются `gpg` (AES256, пароль `BACKUP_PASSPHRASE`) и уходят в S3-бакет в РК, вне сервера (ADR-0008): `backups/YYYY-MM-DD/{postgres.dump.gpg,stevedb.sql.gz.gpg}`.
- Хранение: 14 дней в S3 (`BACKUP_KEEP_DAYS`). На сервере лежит только последняя пара, в `/srv/zeus/backups/`.
- Перед каждым prod-деплоем делается та же копия в `backups/pre-deploy-<tag>/`, до миграций.
- После успешной копии обновляется `/srv/zeus/metrics/backup.prom` (`zeus_backup_last_success_timestamp_seconds`). По ней срабатывает алерт «нет бэкапа > 26 ч» ([monitoring.md](monitoring.md)).
- Раз в месяц: восстановить последний бэкап на staging-копию, проверить количество записей ключевых таблиц и сверку ledger.
- Медиа (фото станций, документы партнёров в S3) этот скрипт не копирует. Они лежат в MinIO на том же сервере, поэтому при потере сервера пропадут. До prod нужна копия вне сервера.

## Настройка на сервере (один раз)

1. Создать у KZ-провайдера бакет и ключ доступа только к нему. Бакет — не публичный, не тот, где фото.
2. Добавить в `/srv/zeus/.env` переменные `BACKUP_S3_*` и `BACKUP_PASSPHRASE` ([deploy.md](deploy.md)). Пароль `BACKUP_PASSPHRASE` хранить также вне сервера, в менеджере паролей: без него копии не расшифровать.
3. Проверить часовой пояс сервера: `timedatectl`.
4. Добавить задачу пользователю `deploy` (`crontab -e`). Если сервер в UTC, 03:00 Алматы = 22:00 UTC:

   ```text
   0 22 * * * bash /srv/zeus/backup.sh >> /srv/zeus/backups/backup.log 2>&1
   ```

5. Запустить один раз вручную: `bash /srv/zeus/backup.sh`. В конце должно быть `backup ok, N bytes`, а в бакете — папка с сегодняшней датой.

## Восстановление

Все команды выполняются на сервере из `/srv/zeus`.

1. Взять копию. Последняя пара лежит в `backups/`. Более старую скачать из S3 (подставить нужную дату):

   ```bash
   v() { grep -m1 "^$1=" .env | cut -d= -f2-; }
   mkdir -p restore
   docker run --rm -v "$PWD/restore:/out" \
     -e RCLONE_CONFIG_BK_TYPE=s3 -e RCLONE_CONFIG_BK_PROVIDER=Other \
     -e RCLONE_CONFIG_BK_ENDPOINT="$(v BACKUP_S3_ENDPOINT)" \
     -e RCLONE_CONFIG_BK_ACCESS_KEY_ID="$(v BACKUP_S3_ACCESS_KEY)" \
     -e RCLONE_CONFIG_BK_SECRET_ACCESS_KEY="$(v BACKUP_S3_SECRET_KEY)" \
     rclone/rclone:1.68 copy "bk:$(v BACKUP_S3_BUCKET)/backups/2026-12-18/" /out
   ```

2. Расшифровать. `gpg` спросит пароль `BACKUP_PASSPHRASE`:

   ```bash
   gpg -d restore/postgres.dump.gpg > restore/postgres.dump
   gpg -d restore/stevedb.sql.gz.gpg | gunzip > restore/stevedb.sql
   ```

3. Остановить `api`, `workers`, `csms`, `steve`: `docker compose stop api workers csms steve`.
4. Postgres:

   ```bash
   docker compose exec -T postgres sh -c 'pg_restore -U "$POSTGRES_USER" --clean --if-exists -d "$POSTGRES_DB"' < restore/postgres.dump
   ```

5. SteVe:

   ```bash
   docker compose exec -T steve-db sh -c 'MYSQL_PWD="$MARIADB_PASSWORD" mariadb -u steve stevedb' < restore/stevedb.sql
   ```

6. Применить миграции: `docker compose run --rm api pnpm prisma migrate deploy`.
7. Запустить сервисы: `docker compose up -d`. Затем сверка ledger и смоук.
8. Удалить `restore/`: там расшифрованные персональные данные.
