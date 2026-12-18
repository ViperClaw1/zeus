# Runbook: мониторинг и алерты

Prometheus, Alertmanager, node-exporter и Grafana работают в `prod.yml` на том же сервере (ADR-0017). Конфиги лежат в `infra/monitoring`, деплой копирует их в `/srv/zeus/monitoring` и перезапускает Prometheus и Alertmanager.

## Настройка (один раз)

1. Создать бота в Telegram через @BotFather и получить токен. Создать группу для алертов, добавить в неё бота и написать в группу любое сообщение.
2. Узнать `chat_id` группы. Это отрицательное число вида `-100…`. Его показывает `https://api.telegram.org/bot<токен>/getUpdates`; открыть этот адрес на своём компьютере, а не в общих чатах.
3. Добавить в `/srv/zeus/.env` переменные `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` и `GRAFANA_ADMIN_PASSWORD` ([deploy.md](deploy.md)). Без `GRAFANA_ADMIN_PASSWORD` compose не запустится.
4. После деплоя проверить:
   - в логах Alertmanager нет строки `TELEGRAM_BOT_TOKEN is not set`: `docker compose logs alertmanager`;
   - память в норме: `docker stats --no-stream`.

## Grafana

```bash
ssh -L 3001:localhost:3001 deploy@<host>
```

Затем открыть `http://localhost:3001` и войти как `admin` с паролем `GRAFANA_ADMIN_PASSWORD`. Нужен дашборд **ZEUS**.

Prometheus наружу не открыт. Посмотреть цели и алерты можно так:

```bash
docker compose exec prometheus wget -qO- localhost:9090/api/v1/alerts
```

## Алерты

| Алерт | Условие | Что делать |
| --- | --- | --- |
| `StationOffline` | Включённая станция офлайн > 5 мин | [station-offline.md](station-offline.md) |
| `LedgerImbalance` | Сумма всех проводок ≠ 0 | [payments-reconciliation.md](payments-reconciliation.md); выплаты партнёрам остановить |
| `StreamBacklog` | > 100 необработанных в `ocpp.*` 5 мин | Логи `api` и `csms`: потребитель упал или завис |
| `OcppCommandsFailing` | > 3 команд `Failed` за 15 мин | SteVe и связь со станцией ([station-offline.md](station-offline.md)) |
| `ServiceDown` | `api`, `csms` или `node` не отвечает на опрос 2 мин | `docker compose ps`, логи сервиса |
| `CsmsNotPolling` | CSMS не опрашивает SteVe > 2 мин | Жив ли `steve` и `steve-db`; логи `csms` |
| `BackupMissing`, `BackupNeverRan` | Нет успешного бэкапа > 26 ч | `/srv/zeus/backups/backup.log`, cron ([backup-restore.md](backup-restore.md)) |
| `DiskSpaceLow` | На `/` свободно < 10 % | `docker system df`, логи, `backups/` |
| `MemoryLow` | Доступно < 10 % RAM 10 мин | `docker stats`; первой выносить Grafana (ADR-0017) |

Telegram находится вне РК: в тексте алерта только номера станций и числа. Новые алерты пишутся так же.

Если упадёт весь сервер, алерт не придёт: внешней проверки `/api/health` пока нет (ADR-0017).
