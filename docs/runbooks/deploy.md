# Runbook: деплой

**staging** — автоматически при merge в `main` (workflow `deploy.yml`, job `staging`).
**prod** — тег `vX.Y.Z` → job `production` ждёт подтверждения в GitHub Environment `production`.

Стек — `infra/compose/prod.yml` (ADR-0008): caddy, api, csms, SteVe + MariaDB, Postgres, Redis, MinIO. Образы `api` и `csms` собирает CI и кладёт в GHCR; на сервере ничего не собирается.

## Первичная настройка сервера (один раз)

Пошагово, с проверками и разбором типичных ошибок — [staging-setup.md](staging-setup.md).

Сервер: Hoster.kz Cloud 1-2-50 (staging), Ubuntu 24.04.

1. DNS: A-запись домена staging на IP сервера. Пока домена нет — `<ip-через-дефисы>.sslip.io` (например `89-126-201-123.sslip.io`): публичный DNS sslip.io сам отвечает IP из имени, Caddy получает на это имя сертификат Let's Encrypt. Через sslip.io идёт только DNS-запрос, трафик — напрямую на сервер в РК. Переход на настоящий домен — смена `DOMAIN` / `STAGING_DOMAIN` и пересборка мобильной staging-сборки.
2. Под root:
   - пользователь `deploy` с входом по SSH-ключу; в `/etc/ssh/sshd_config` — `PasswordAuthentication no`, `PermitRootLogin prohibit-password`;
   - `apt install -y rsync` (им деплой копирует файлы);
   - `ufw allow 22,80,443/tcp && ufw enable`;
   - Docker Engine + compose plugin по инструкции docs.docker.com, `usermod -aG docker deploy`;
   - swap 2 ГБ: `fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile`, строка в `/etc/fstab`;
   - `mkdir -p /srv/zeus/admin-web /srv/zeus/site && chown -R deploy: /srv/zeus`. В `site/` workflow кладёт страницы из `infra/site/` (политика конфиденциальности, удаление аккаунта).
3. Ключ деплоя: `ssh-keygen -t ed25519 -f zeus-deploy` (локально); `zeus-deploy.pub` → `~deploy/.ssh/authorized_keys`; приватный — в секрет GitHub (ниже), локальную копию удалить.
4. `/srv/zeus/.env` (`chmod 600`, владелец `deploy`) — переменные ниже. Его же compose читает для подстановок в `compose.yml`.
5. GitHub → Settings:
   - Environments → `staging`: секреты `DEPLOY_SSH_KEY` (приватный ключ), `DEPLOY_HOST` (IP или домен);
   - Variables (репозиторий): `STAGING_DOMAIN` (без схемы, например `staging.example.kz`), позже `PROD_DOMAIN`.
6. Merge в `main` (или Actions → Deploy → Run workflow) → первый деплой. Первый старт SteVe и MariaDB — до 3 мин.
7. SteVe — только через SSH-туннель: `ssh -L 18180:localhost:8180 deploy@<host>`, затем `http://localhost:18180/steve/manager` (локальный порт не 8180: его занимает SteVe из dev-стенда, и браузер молча попадёт в него):
   - Settings → Heartbeat interval = 1 мин (см. [station-offline.md](station-offline.md)); станция узнаёт интервал из ответа на BootNotification, поэтому уже подключённые станции после смены нужно перезагрузить, иначе их через 2,5 мин пометит offline;
   - Charge Points → Add — chargeBoxId каждой станции (автоматическая регистрация на сервере выключена).
8. Станция в нашей админке с тем же `ocppId`, что chargeBoxId в SteVe.
9. Станция настраивается на `wss://<домен>/steve/websocket/CentralSystemService/<chargeBoxId>`.

### `/srv/zeus/.env`

Значения генерируются на месте (`openssl rand -base64 32`), в git и чаты не попадают. Один файл на все сервисы — допустимо для staging; к prod — отдельные файлы по сервисам.

| Переменная | Значение / откуда |
| --- | --- |
| `DOMAIN` | домен staging (Caddy, TLS от Let's Encrypt) |
| `GH_REPO` | `<owner>/<repo>` в нижнем регистре — для ручных `docker compose` на сервере |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Postgres |
| `DATABASE_URL` | `postgresql://<user>:<password>@postgres:5432/<db>` |
| `REDIS_URL` | `redis://redis:6379` |
| `JWT_ACCESS_SECRET` | случайная строка ≥ 32 байт |
| `NODE_ENV` | `staging` на staging (с `production` API требует S3 и запрещает `OTP_TEST_MODE`, ADR-0014); `production` — только на prod |
| `OTP_TEST_MODE` | `true` только на staging, пока нет SMS-провайдера; на prod — нет |
| `OTP_REVIEW_PHONE` | номер для ревью App Store и Google Play (`+7XXXXXXXXXX`), код `000000`, только клиент ([auth](../specs/auth.md)); можно и на prod. Пусто — номера нет |
| `CORS_ORIGINS` | пусто: админка и API на одном домене |
| `AUTH_COOKIE_PATH` | не задавать: `/api/v1/auth` зашит в `prod.yml` под префикс Caddy (ADR-0015) |
| `AUTH_COOKIE_SECURE` | не задавать (по умолчанию `true`); `false` только в dev по http, с `NODE_ENV=production` API не стартует |
| `S3_ACCESS_KEY`, `S3_SECRET_KEY` | логин и пароль MinIO на этом же сервере, произвольные (`openssl rand -hex 12` и `-hex 24`); обязательны — без них compose не стартует. `S3_ENDPOINT`, `S3_BUCKET`, `S3_PUBLIC_URL` не задавать: они в `prod.yml` ([staging-setup.md](staging-setup.md), раздел 11) |
| `FCM_PROJECT_ID`, `FCM_CLIENT_EMAIL`, `FCM_PRIVATE_KEY` | из JSON-ключа сервисного аккаунта Firebase (`project_id`, `client_email`, `private_key` — с `\n` одной строкой); без них push не отправляются |
| `PAYMENTS_ACQUIRER` | `fake` на staging (тестовый эквайер, ADR-0018); на prod не задавать до договора — пополнение картой ответит 503 |
| `KASPI_ALLOWED_IPS` | IP Kaspi через запятую (по протоколу `194.187.247.152`) — только с них отвечает `GET /payments/kaspi`; пусто — закрыто. На staging — IP машины, с которой проверяете `curl` ([manual-testing](manual-testing.md#kaspi)) |
| `PUBLIC_API_URL` | адрес API, каким его видят клиенты, без `/` в конце (`https://<домен>/api`); из него строятся ссылки на тестовые чеки |
| `FISCAL_PROVIDER` | `fake` на staging (тестовые чеки, ADR-0019); на prod не задавать до договора Webkassa — чеки ждут, алерт `FiscalQueueBacklog` |
| `SENTRY_DSN` | DSN проекта Sentry для бэкенда (один на API и CSMS, различаются тегом `service`); пусто — ошибки не отправляются |
| `SENTRY_ENVIRONMENT` | `staging` или `production` (по умолчанию — `NODE_ENV`); `SENTRY_RELEASE` не задавать — подставляется тег образа в `prod.yml` |
| `BACKUP_S3_ENDPOINT`, `BACKUP_S3_BUCKET`, `BACKUP_S3_ACCESS_KEY`, `BACKUP_S3_SECRET_KEY` | S3-бакет для бэкапов у провайдера в РК, отдельный от фото и непубличный; `BACKUP_S3_REGION` — если провайдер требует (по умолчанию `us-east-1`) ([backup-restore.md](backup-restore.md)) |
| `BACKUP_PASSPHRASE` | пароль шифрования бэкапов, случайная строка ≥ 32 символов; копию хранить вне сервера |
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` | бот и группа для алертов ([monitoring.md](monitoring.md)); пусто — алерты не отправляются |
| `GRAFANA_ADMIN_PASSWORD` | пароль `admin` в Grafana; обязателен — без него compose не стартует |
| `MARIADB_ROOT_PASSWORD`, `MARIADB_PASSWORD` | MariaDB SteVe |
| `DB_PASSWORD` | = `MARIADB_PASSWORD` (так его читает SteVe) |
| `AUTH_USER`, `AUTH_PASSWORD` | вход в UI SteVe |
| `WEBAPI_VALUE` | пароль REST API SteVe |
| `CSMS_RO_PASSWORD` | пользователь `csms_ro` (только чтение); применяется при первом старте тома `steve-db` |
| `STEVE_API_URL` | `http://steve:8180/steve/api/v1` |
| `STEVE_API_USER` | = `AUTH_USER` |
| `STEVE_API_PASSWORD` | = `WEBAPI_VALUE` |
| `STEVE_DB_URL` | `mysql://csms_ro:<CSMS_RO_PASSWORD>@steve-db:3306/stevedb` |

`CSMS_RO_PASSWORD` и пароли MariaDB задаются до первого старта: init-скрипт и `MARIADB_*` срабатывают только на пустом томе. Сменить потом — `ALTER USER` в MariaDB.

## Шаги (prod)

1. Убедиться, что staging зелёный и прошёл смоук: вход, карта, старт/стоп на симуляторе, пополнение тестовой картой.
2. `git tag vX.Y.Z && git push --tags`.
3. Подтвердить деплой в Actions → Environments → production.
4. Workflow: pull образов из GHCR → `prisma migrate deploy` → `docker compose up -d` → health-check `/health`.
5. Проверить Grafana (ошибки 5xx, станции онлайн) 15 минут.

## Откат

1. На сервере: `cd /srv/zeus && TAG=<прошлый sha или vX.Y.Z> docker compose up -d` (образы прошлых версий лежат в GHCR).
2. Миграции только аддитивные (expand/contract) — откат кода без отката схемы безопасен.
3. Если миграция ломающая — восстановление из бэкапа (backup-restore.md), согласовать с заказчиком.
