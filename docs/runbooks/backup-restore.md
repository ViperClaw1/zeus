# Runbook: бэкапы и восстановление

- Ежедневно 03:00 Asia/Almaty: `pg_dump -Fc` → S3 (`backups/postgres/YYYY-MM-DD.dump`), хранение 14 дней.
- Раз в месяц: восстановление последнего бэкапа на staging-копию, проверка количества записей ключевых таблиц и сверки ledger.

## Восстановление

1. Остановить `api`, `workers`, `csms`.
2. `pg_restore --clean --if-exists -d zeus <dump>`.
3. `prisma migrate deploy`.
4. Запустить сервисы, сверка ledger, смоук.
