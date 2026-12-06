# Runbook: деплой

**staging** — автоматически при merge в `main` (workflow `deploy.yml`, job `staging`).
**prod** — тег `vX.Y.Z` → job `production` ждёт подтверждения в GitHub Environment `production`.

## Шаги (prod)

1. Убедиться, что staging зелёный и прошёл смоук: вход, карта, старт/стоп на симуляторе, пополнение тестовой картой.
2. `git tag vX.Y.Z && git push --tags`.
3. Подтвердить деплой в Actions → Environments → production.
4. Workflow: pull образов из GHCR → `prisma migrate deploy` → `docker compose up -d` → health-check `/health`.
5. Проверить Grafana (ошибки 5xx, станции онлайн) 15 минут.

## Откат

1. `docker compose -f infra/compose/prod.yml pull` с прошлым тегом: задать `ZEUS_TAG=vX.Y.(Z-1)` и `up -d`.
2. Миграции только аддитивные (expand/contract) — откат кода без отката схемы безопасен.
3. Если миграция ломающая — восстановление из бэкапа (backup-restore.md), согласовать с заказчиком.
