# Runbook: подготовка prod

Чек-лист к дню, когда будет сервер в РК. Сервер поднимается так же, как staging ([staging-setup.md](staging-setup.md), разделы 1–6 и 11); здесь — только отличия и то, без чего prod не выкатывать. Справочник переменных — [deploy.md](deploy.md#srvzeusenv).

Обозначения те же: **ПК** — у себя, **сервер** — SSH под `deploy` в `/srv/zeus`. Секреты не вставлять в чаты, тикеты и AI-ассистентов.

## 0. Что должно быть до начала

| Что | От кого | Без этого |
| --- | --- | --- |
| Сервер в РК (≥ 4 ГБ RAM, 80 ГБ диск, Ubuntu 24.04), публичный IPv4 | заказчик | нет prod |
| Договор SMS-провайдера и имя отправителя ([ADR-0014](../adr/0014-sms-gateway.md)) | заказчик | API в production не стартует. В коде есть только тестовый провайдер, с `OTP_TEST_MODE=false` API отказывается запускаться. Сначала — класс провайдера (B, ~4 ч) |
| S3-бакет для бэкапов у провайдера в РК ([backup-restore.md](backup-restore.md)) | заказчик | нет копий вне сервера |
| Номер для ревью сторов (`OTP_REVIEW_PHONE`) | заказчик | ревью App Store и Google Play без входа |
| Договоры эквайера, Kaspi, Webkassa | заказчик | prod работает: пополнение картой → 503, Kaspi закрыт (пустой `KASPI_ALLOWED_IPS`), чеки копятся в очереди. Принимать деньги так нельзя |

## 1. Сервер

Как [staging-setup](staging-setup.md) раздел 1, но:

- swap 4 ГБ вместо 2;
- `timedatectl set-timezone UTC` (cron бэкапов рассчитан на UTC);
- автообновления безопасности: `apt install -y unattended-upgrades`;
- SSH: пароль и root по паролю выключить сразу после входа по ключу (staging-setup, раздел 2).

Проверка: `docker compose version && swapon --show && ufw status && timedatectl | grep 'Time zone'`.

## 2. DNS и сертификат

Корень `zeus-energy.kz` оставлен под prod: на него уже рассчитаны `apps/mobile/lib/main_prod.dart` и сборка админки (`PROD_DOMAIN`).

1. Hoster.kz → DNS `zeus-energy.kz`: запись `@` типа A → IP prod-сервера (TTL 600). Записи `www`, `mail`, MX, SPF не трогать. AAAA не добавлять ([staging-setup](staging-setup.md), раздел 10).
2. **ПК**: `Resolve-DnsName zeus-energy.kz -Server 8.8.8.8` → IP prod. Пока не отвечает — дальше не идти: Caddy не получит сертификат.

## 3. `/srv/zeus/.env`

Пароли генерировать на сервере (`openssl rand -hex 24`), `chmod 600 .env`. Отличия от staging:

| Переменная | prod | Почему |
| --- | --- | --- |
| `NODE_ENV` | `production` | Включает проверки при старте (ниже) |
| `OTP_TEST_MODE` | не задавать | С `true` API в production не стартует |
| `OTP_REVIEW_PHONE` | номер ревью | Единственный вход с `000000`, только клиент ([auth](../specs/auth.md)) |
| `DOMAIN` | `zeus-energy.kz` | |
| `PUBLIC_API_URL` | `https://zeus-energy.kz/api` | |
| `JWT_ACCESS_SECRET` | `openssl rand -hex 32` | < 32 символов — не стартует; **не копировать со staging** |
| `PAYMENTS_ACQUIRER`, `FISCAL_PROVIDER` | не задавать до договоров | `fake` в production запрещён |
| `KASPI_ALLOWED_IPS` | пусто до договора, затем IP из протокола Kaspi | Пусто — `GET /payments/kaspi` всем 403 |
| `FCM_*` | ключ сервисного аккаунта **prod**-проекта Firebase | Без них push не уходят (в логе предупреждение) |
| `SENTRY_ENVIRONMENT` | `production` | |
| `BACKUP_*`, `TELEGRAM_*`, `GRAFANA_ADMIN_PASSWORD` | свои, не со staging | Алерты prod — в отдельную группу Telegram |
| `AUTH_*`, `MARIADB_*`, `CSMS_RO_PASSWORD` | до первого старта | Применяются один раз на пустом томе |

Все пароли prod — новые, ни один не совпадает со staging. Копию `BACKUP_PASSPHRASE` положить в менеджер паролей.

**Проверки при старте.** С `NODE_ENV=production` API не запускается, если:

- `OTP_TEST_MODE=true`;
- `JWT_ACCESS_SECRET` короче 32 символов;
- нет S3 (`S3_*`);
- `AUTH_COOKIE_SECURE=false`;
- `PAYMENTS_ACQUIRER=fake` или `FISCAL_PROVIDER=fake`;
- `OTP_REVIEW_PHONE` в неверном формате.

Список — `backend/api/src/config/env.ts` (`assertProduction`), тесты — `env.spec.ts`. Сообщение об ошибке — первая строка `logs api`.

**Отдельные env-файлы.** Сейчас `prod.yml` раздаёт один `.env` всем сервисам: SteVe и MariaDB видят пароли API, и наоборот. Для staging это допустимо, для prod — нет. До первого prod-деплоя (B, ~2 ч): разбить на `api.env`, `csms.env`, `steve.env`, `postgres.env` и т. д., прописать `env_file:` по сервисам в `prod.yml` и проверить на staging.

## 4. GitHub

1. Settings → Environments → **New environment** `production`:
   - **Required reviewers** — B и F (деплой ждёт подтверждения одного из них);
   - **Deployment branches and tags** → Selected → правило для тегов `v*`;
   - секреты `DEPLOY_SSH_KEY` (новый ключ, не staging) и `DEPLOY_HOST`.
2. Settings → Variables: `PROD_DOMAIN` = `zeus-energy.kz`. По нему собирается админка и идёт smoke-тест.

## 5. Первый деплой

1. На staging всё зелёное и смоук пройден ([deploy.md](deploy.md), «Шаги (prod)», п. 1).
2. `git tag v1.0.0 && git push origin v1.0.0` → Actions → Deploy → подтвердить `production`.
3. Workflow сам: копия БД (`pre-deploy-<tag>`), `prisma migrate deploy`, `up -d`, smoke `https://zeus-energy.kz/api/health`.
4. **Сервер** (с `export TAG=…`, [staging-setup](staging-setup.md), раздел 6): `docker compose ps` — все `running`; `docker compose logs --tail=40 api` — без ошибок.

## 6. После деплоя

1. **SteVe** через туннель ([staging-setup](staging-setup.md), раздел 7): heartbeat 1 мин, chargeBoxId каждой станции.
2. **Станции** — в админке, тот же `ocppId`, адрес станции `wss://zeus-energy.kz/steve/websocket/CentralSystemService/<chargeBoxId>`. Симулятор и тестовую станцию на prod не ставить.
3. **Первый админ** — номер заказчика, SQL на сервере (UI для этого нет): `INSERT INTO users (id, phone, role) VALUES (gen_random_uuid(), '+7…', 'admin');`.
4. **Номер ревью**: войти им один раз в prod-сборке, проверить карту и профиль. Баланс не пополнять ([auth](../specs/auth.md)). Номер и код `000000` — в App Store Connect (App Review Information → Sign-in required) и Google Play Console (App content → App access).
5. **Бэкапы**: cron и ручной прогон ([backup-restore.md](backup-restore.md), «Настройка на сервере»). Затем один раз восстановить копию на staging и сверить число записей.
6. **Медиа**: фото и договоры партнёров лежат только в MinIO на сервере ([backup-restore.md](backup-restore.md), п. «Медиа»). До пилота настроить копию бакета `zeus-media` в бакет бэкапов (`mc mirror` в cron), иначе при потере сервера они пропадут.
7. **Мониторинг**: Telegram-группа prod, тестовый алерт, Grafana ([monitoring.md](monitoring.md)).

## 7. Проверка готовности

- [ ] `https://zeus-energy.kz/api/health` → `{"status":"ok"}`, сертификат Let's Encrypt
- [ ] `https://zeus-energy.kz/` — админка, вход по SMS на номер заказчика
- [ ] prod-сборка приложения: вход номером ревью, карта со станциями
- [ ] push: старт зарядки на prod-устройстве
- [ ] бэкап за сегодня есть в S3, восстановление проверено
- [ ] Telegram получает алерты prod, Sentry получает ошибки с `environment=production`
- [ ] `docker compose config` не запускался и `.env` не открывался в редакторе с облачным ассистентом
- [ ] доступы (сервер, GitHub, Firebase, сторы, Hoster.kz) переданы заказчику по списку из договора

## Откат

[deploy.md](deploy.md), «Откат».
