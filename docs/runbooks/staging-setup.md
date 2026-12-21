# Runbook: поднять staging с нуля

Пошагово, с проверкой после каждого шага. Справочник переменных и prod — [deploy.md](deploy.md). Составлен по первому развёртыванию 2026-12-11 (Hoster.kz Cloud 1-2-50, Ubuntu 24.04, `89-126-201-123.sslip.io`); раздел «Проблемы» — всё, на чём тогда застряли.

Обозначения: **ПК** — PowerShell или Git Bash у себя; **сервер** — SSH под `deploy` в `/srv/zeus`. Секреты (ключи, пароли, `.env`) не вставлять в чаты, тикеты и AI-ассистентов; на сервере не открывать `.env` в редакторе с облачным ассистентом.

## 1. Сервер

Под root (консоль Hoster.kz или SSH с паролем, пока он включён):

```bash
adduser --disabled-password --gecos '' deploy
apt update && apt install -y rsync          # нужен деплою: без него job падает за ~9 с
ufw allow 22,80,443/tcp && ufw enable
fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
# Docker Engine + compose plugin — по docs.docker.com/engine/install/ubuntu
usermod -aG docker deploy
mkdir -p /srv/zeus/admin-web && chown -R deploy: /srv/zeus
```

Проверка: `docker --version && docker compose version && swapon --show && ufw status`.

Docker публикует порты в обход ufw, поэтому в `prod.yml` наружу открыты только 80/443 и 8189 (видео WebRTC, UDP и TCP), а SteVe привязан к `127.0.0.1:8180`.

## 2. SSH-ключи

Два ключа с разными ролями — так ключ CI можно отозвать, не потеряв свой доступ.

**ПК:**

```powershell
ssh-keygen -t ed25519 -f "$HOME\.ssh\zeus-deploy"    # для CI
ssh-keygen -t ed25519 -f "$HOME\.ssh\zeus-personal"  # для себя
Get-Content "$HOME\.ssh\zeus-deploy.pub", "$HOME\.ssh\zeus-personal.pub"
```

В PowerShell `~` для ssh не раскрывается — пишите `$HOME\...`.

**Сервер (root):** обе строки `.pub` → `/home/deploy/.ssh/authorized_keys` (`mkdir -p`, `chmod 700 .ssh`, `chmod 600 authorized_keys`, `chown -R deploy:`).

**ПК**, `~\.ssh\config`:

```text
Host zeus-staging
  HostName 89.126.201.123
  User deploy
  IdentityFile ~/.ssh/zeus-personal
  IdentitiesOnly yes
```

Проверка: `ssh zeus-staging "echo ok"` — **с ПК**, не с сервера (ssh изнутри сервера идёт на сам сервер и ищет ключи там).

Только после успешного входа по ключу — отключить пароль (root): `PasswordAuthentication no`, `PermitRootLogin prohibit-password` в `/etc/ssh/sshd_config`; проверить, что `/etc/ssh/sshd_config.d/*.conf` их не переопределяет; `systemctl restart ssh`. Старую сессию не закрывать, пока новая не вошла.

## 3. `/srv/zeus/.env`

Создаётся на сервере под `deploy`, пароли — `openssl rand -hex 24` (hex: без символов, ломающих URL в `DATABASE_URL`). `chmod 600 .env`. Полный список — [deploy.md](deploy.md#srvzeusenv). То, что легко перепутать:

| Переменная | Staging | Почему |
| --- | --- | --- |
| `NODE_ENV` | `staging` | В образе зашит `production`; с ним API требует S3 и запрещает `OTP_TEST_MODE` |
| `OTP_TEST_MODE` | `true` | Реального SMS-провайдера нет; с `false` API не стартует (ADR-0014). Код входа — `000000` |
| `GH_REPO` | `viperclaw1/zeus` | GHCR принимает только нижний регистр |
| `DOMAIN` | `staging.zeus-energy.kz` | До 2026-12-18 — `89-126-201-123.sslip.io`; переезд — раздел 10 |
| `AUTH_USER`, `AUTH_PASSWORD`, `CSMS_RO_PASSWORD`, `MARIADB_*` | задать **до первого старта** | SteVe и MariaDB записывают их в свою базу один раз, на пустом томе; потом правка `.env` ни на что не влияет |
| `S3_ACCESS_KEY`, `S3_SECRET_KEY` | случайные, раздел 11 | Без них compose не стартует, деплой падает |

## 4. GitHub

- Settings → Environments → `staging` → секреты: `DEPLOY_SSH_KEY` — **приватный** `zeus-deploy` целиком (`Get-Content "$HOME\.ssh\zeus-deploy" -Raw | Set-Clipboard`, от `-----BEGIN` до `-----END`); `DEPLOY_HOST` = `89.126.201.123`.
- Settings → Variables: `STAGING_DOMAIN` = `staging.zeus-energy.kz` (до раздела 10 — `89-126-201-123.sslip.io`).
- После этого `zeus-deploy` на ПК больше не нужен — удалить.

## 5. Первый деплой

Actions → Deploy → Run workflow (или merge в `main`). Ожидаемо: сборка образов и админки, `Deploy over SSH` ~3 мин, `Smoke test` — `https://<домен>/api/health`.

Если smoke упал только по времени (SteVe и MariaDB первый раз стартуют до 3 мин) — Re-run failed jobs.

## 6. Ручные команды на сервере

`TAG` задаёт CI; вручную его нет, и compose собирает ссылку `.../api:` → `invalid reference format`. Тег — короткий SHA выкаченного коммита, виден в имени образа:

```bash
cd /srv/zeus
docker image ls ghcr.io/viperclaw1/zeus/api     # ghcr.io/viperclaw1/zeus/api:723e87c → TAG=723e87c
export TAG=723e87c
docker compose -f compose.yml ps -a
docker compose -f compose.yml logs --tail=40 api
```

Файл на сервере — `compose.yml` (копия `infra/compose/prod.yml`). `docker compose config` не запускать: печатает все секреты. `logs -f` не заканчивается сам — выход Ctrl+C.

## 7. SteVe

**ПК** — туннель (окно держать открытым):

```powershell
ssh -L 18180:localhost:8180 zeus-staging
```

Браузер: `http://localhost:18180/steve/manager`, вход `AUTH_USER` / `AUTH_PASSWORD` из серверного `.env` (посмотреть на сервере: `grep -E '^AUTH_' .env`). Локальный порт именно 18180: 8180 занят dev-стендом, и ssh лишь предупреждает о занятом порте — браузер молча попадёт в локальный SteVe.

1. Data Management → Settings → Heartbeat Interval = `1` → Update.
2. Data Management → Charge Points → Add New → ChargeBox ID (точно как в станции, с регистром) → Add.

Станция узнаёт heartbeat только при подключении (BootNotification) — после смены интервала перезагрузить уже подключённые станции, иначе через 2,5 мин их пометит offline.

## 8. Станция в нашей БД

Пока нет админки — SQL на сервере (пример для симулятора `SIM-1`, 120 ₸/кВт·ч, два коннектора):

```bash
docker compose -f compose.yml exec -T postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB"' <<'SQL'
INSERT INTO stations (id, number, name, address, lat, lon, ocpp_id, price_per_kwh)
VALUES (gen_random_uuid(), 1, 'Симулятор', 'тест', 43.2329, 76.9051, 'SIM-1', 12000)
ON CONFLICT (ocpp_id) DO NOTHING;
INSERT INTO connectors (id, station_id, ocpp_connector_id, type, current_type, power_kw)
SELECT gen_random_uuid(), id, c.n, c.t::"ConnectorType", c.ct::"CurrentType", c.kw
FROM stations, (VALUES (1,'CCS2','DC',60), (2,'TYPE2','AC',22)) AS c(n,t,ct,kw)
WHERE ocpp_id = 'SIM-1'
ON CONFLICT DO NOTHING;
SQL
```

Станция партнёра требует ещё `partner_id` и `partner_rate_bp` (см. [partner-mode](../specs/partner-mode.md)).

## 9. Проверка цепочки симулятором

**ПК**, Git Bash:

```bash
cd /d/zeus/tools/ocpp-sim
node src/main.ts --url wss://staging.zeus-energy.kz/steve/websocket/CentralSystemService --id SIM-1 --quiet
```

Ждём `station SIM-1 online`. Во втором окне — хелперы [manual-testing](manual-testing.md) против staging:

```bash
export API=https://staging.zeus-energy.kz/api/v1
export PHONE=+77071234567                      # +7 и ровно 10 цифр
source /d/zeus/docs/runbooks/manual-testing.sh
otp                                            # 204
login verify "{\"phone\":\"$PHONE\",\"code\":\"000000\"}"
tok
conn Симулятор CCS2                            # имя станции из шага 8
curl -s $API/stations/$STATION -H "authorization: Bearer $TOKEN" | jq '{online, connectors: [.connectors[] | {type, status}]}'
```

Ожидаем `online: true`, коннекторы `available`. Зарядка:

```bash
# сервер: тестовые деньги (только при OTP_TEST_MODE=true; номер должен один раз войти)
docker compose -f compose.yml exec api node dist/ledger/grant.cli.js +77071234567 1000
# ПК
S=$(charge | tee /dev/stderr | jq -r .id); watch sessions/$S
curl -s $API/wallet -H "authorization: Bearer $TOKEN" | jq
```

`otpreset` и `bal` работают только с локальным docker — на staging баланс смотреть через `/wallet`, а 429 на OTP пережидать.

## 10. Свой домен и всё, что добавилось после первого развёртывания

Домен `zeus-energy.kz` куплен на Hoster.kz, DNS — `ns1.hoster.kz`. Staging — `staging.zeus-energy.kz`; корень `zeus-energy.kz` остаётся под будущий prod-сервер. Порядок важен: воркфлоу включать последними, иначе первый же пуш в `main` выкатит staging со старыми настройками.

1. **DNS** (личный кабинет Hoster.kz → домен `zeus-energy.kz` → DNS / ресурсные записи):

   | Имя | Тип | Значение | Зачем |
   | --- | --- | --- | --- |
   | `staging` | A | `89.126.201.123` | Staging; TTL 600, после переезда можно 3600 |

   Остальные записи (`@`, `www`, `mail`, MX, SPF) Hoster создал сам, их не трогать. Вторую SPF-запись не добавлять: две SPF на одном имени — ошибка. CAA в панели Hoster нет, она необязательна: без неё Let's Encrypt выдаёт сертификат как обычно. AAAA не добавлять: если IPv6 сервера не настроен, Let's Encrypt проверит по нему и не выдаст сертификат.

   Проверка (**ПК**): `Resolve-DnsName staging.zeus-energy.kz -Server 8.8.8.8` → `89.126.201.123`. Пока не отвечает — дальше не идти.
2. **Сервер**, `/srv/zeus/.env` (команды ничего не печатают):

   ```bash
   cd /srv/zeus
   sed -i 's/^DOMAIN=.*/DOMAIN=staging.zeus-energy.kz/' .env
   echo "GRAFANA_ADMIN_PASSWORD=$(openssl rand -hex 24)" >> .env
   echo "BACKUP_PASSPHRASE=$(openssl rand -hex 32)" >> .env
   grep -c '^DOMAIN=staging.zeus-energy.kz$' .env    # 1
   ```

   Пароль бэкапов сохранить и вне сервера (менеджер паролей): `grep ^BACKUP_PASSPHRASE .env`. Остальное — когда будет: `TELEGRAM_*` ([monitoring.md](monitoring.md)), `BACKUP_S3_*` ([backup-restore.md](backup-restore.md)), `SENTRY_DSN`, `FCM_*` ([deploy.md](deploy.md#srvzeusenv)).
3. **GitHub** → Settings → Variables: `STAGING_DOMAIN` = `staging.zeus-energy.kz`, `API_BASE_URL_STAGING` = `https://staging.zeus-energy.kz/api/v1` (сборка админки в `flutter.yml`).
4. **Мобайл:** адрес API зашит в `apps/mobile/lib/main_staging.dart` (`staging.zeus-energy.kz`) и `main_prod.dart` (`zeus-energy.kz`), исправлено 2026-12-20. Сборки старше этой даты обращаются к чужим доменам `staging.zeus.kz` и `zeus.kz`: не раздавать, переустановить.
5. **Деплой:** включить воркфлоу (`gh workflow enable` по одному: `backend.yml`, `flutter.yml`, `contract.yml`, `ocpp-sim.yml`, последним `deploy.yml`) → Actions → Deploy → Run workflow. Caddy сам получит сертификат на новое имя при старте. Если сертификат не появился — **сервер**: `docker compose -f compose.yml up -d --force-recreate caddy` (с `export TAG=…`, шаг 6) и `logs caddy`.
6. **Проверка:**
   - `curl -fsS https://staging.zeus-energy.kz/api/health` → `{"status":"ok"}`;
   - `https://staging.zeus-energy.kz/` — админка, вход `000000`;
   - сервер: `docker compose -f compose.yml ps` — все `running`, `docker stats --no-stream` — память;
   - старое имя `89-126-201-123.sslip.io` больше не отвечает: Caddy обслуживает только `DOMAIN`.
7. **Станции и симулятор:** `wss://staging.zeus-energy.kz/steve/websocket/CentralSystemService/<chargeBoxId>`; хелперы — `export API=https://staging.zeus-energy.kz/api/v1`.
8. **Бэкапы и мониторинг:** cron и проверка — [backup-restore.md](backup-restore.md) «Настройка на сервере»; Telegram и Grafana — [monitoring.md](monitoring.md).

## 11. Хранилище файлов (MinIO)

Фото станций и договоры партнёров лежат в MinIO на этом же сервере (ADR-0008), том `zeus_minio`. Наружу Caddy отдаёт только фото: `https://<домен>/media/stations/…`. Договоры читает только API.

1. **Сервер**, до деплоя: место и память — `df -h / && free -m`.
2. **Сервер**, ключи (команды ничего не печатают; запускать один раз):

   ```bash
   cd /srv/zeus
   grep -c '^S3_' .env                                   # 0; иначе сначала убрать старые S3_*
   echo "S3_ACCESS_KEY=$(openssl rand -hex 12)" >> .env
   echo "S3_SECRET_KEY=$(openssl rand -hex 24)" >> .env
   ```

3. **Деплой** — merge в `main` или Actions → Deploy. Бакет `zeus-media` и доступ к фото API создаёт сам при первой загрузке.
4. **Проверка** на сервере (с `export TAG=…`, раздел 6): `docker compose ps minio` — `running`, `docker stats --no-stream` — память. Затем в админке загрузить тестовый PDF в карточке партнёра и скачать его. Без загрузок `https://<домен>/media/stations/x` отвечает 404 или 403.

Ключи можно сменить: поправить `.env` и выполнить `docker compose up -d minio api`. `docker compose down -v` не запускать: удалит файлы вместе с базами. Копии файлов вне сервера пока нет ([backup-restore.md](backup-restore.md)).

## 12. Постоянная тестовая станция (только staging)

Чтобы «ГЕЙТ 24» (ocppId `GATE-D70`) всегда была онлайн для показа и проверки push с телефона, на сервере работает симулятор `tools/ocpp-sim` вне compose. Исходники скопированы в `/srv/zeus/sim/src`:

```bash
docker run -d --name zeus-sim-gate24 --restart unless-stopped -v /srv/zeus/sim:/app -w /app node:24-alpine \
  sh -c "[ -d node_modules/ws ] || npm i --no-save ws@8; exec node src/main.ts --url wss://<домен>/steve/websocket/CentralSystemService --id GATE-D70 --power 160 --meter-interval 5 --quiet"
```

Лог — `docker logs zeus-sim-gate24`. Обновить после правок симулятора: `scp tools/ocpp-sim/src/*.ts` в `/srv/zeus/sim/src/`, затем `docker restart zeus-sim-gate24`. Убрать: `docker rm -f zeus-sim-gate24`. Не запускать второй симулятор с тем же `--id`: две «станции» вытесняют друг друга. На prod не ставить.

## Проблемы, которые уже встречались

| Симптом | Причина | Решение |
| --- | --- | --- |
| `Deploy → staging` падает за ~9 с | Нет `rsync` на сервере или секрета `DEPLOY_SSH_KEY` | Шаг 1 (`apt install rsync`), шаг 4 |
| `ssh` под root с сервера просит пароль | Команда запущена на самом сервере, ключа там нет | Запускать с ПК |
| `Load key ...: invalid format` | Файл ключа на ПК испорчен (пересохранён редактором, лишние символы при копировании) | Новый личный ключ (шаг 2), добавить `.pub` через консоль Hoster.kz |
| Smoke: 502 от Caddy | API не поднялся | `logs api` (шаг 6) |
| `OTP_TEST_MODE=true is forbidden in production` | `NODE_ENV=production` в `.env` | `NODE_ENV=staging`, `OTP_TEST_MODE=true` |
| `S3_ENDPOINT, ... are required in production` | То же | То же |
| `set S3_ACCESS_KEY in .env` при деплое | Нет ключей MinIO | Раздел 11, п. 2 |
| `Real SMS provider is not implemented yet` | `OTP_TEST_MODE=false` | `OTP_TEST_MODE=true` |
| `TAG variable is not set` / `invalid reference format` | Ручной `docker compose` без `TAG` | `export TAG=<sha>` (шаг 6) |
| `syntax error near unexpected token newline` | Скопирован плейсхолдер `<...>` буквально | Подставить реальное значение |
| SteVe: «Your name or password is incorrect» | Браузер попал в локальный SteVe (порт 8180) или `AUTH_*` сменили после первого старта | Туннель на 18180 (шаг 7); иначе — сброс тома SteVe (ниже) |
| Симулятор: `HTTP 404 on upgrade`; в логе SteVe `ChargeBoxId 'X' is not recognized` | Станция не добавлена в SteVe (автоматическая регистрация выключена) | Шаг 7, п. 2 |
| `csms poll failed: SteVe ...: HTTP 401` | SteVe ещё стартует или `STEVE_API_PASSWORD` ≠ `WEBAPI_VALUE` | Подождать конца старта; затем сверить переменные |
| Станция `StationDisconnected` через ~2,5 мин после подключения | Станция подключилась до смены heartbeat на 1 мин | Перезагрузить станцию (симулятор — перезапустить) |
| `GET /stations` → 401 | Нужен токен | `login`, `tok`, заголовок `authorization` |
| `GET /api/v1` → 404 | Это префикс, не эндпоинт | Проверять `/api/health` |
| `login` → 404 `NOT_FOUND` | Хелпер вызван без аргументов | `login verify '<json>'` (шаг 9) |
| В логах SteVe при старте `Unknown table ... 1051` | Миграция на пустой базе делает `DROP ... IF EXISTS` | Норма |

### Сброс SteVe и MariaDB

Удаляет все станции и транзакции SteVe; на staging, пока нет реальных станций, это безопасно. Применяет текущие `AUTH_*`, `MARIADB_*`, `CSMS_RO_PASSWORD`.

```bash
cd /srv/zeus && export TAG=<sha>
docker compose -f compose.yml stop csms steve steve-db
docker compose -f compose.yml rm -f steve steve-db
docker volume rm zeus_steve-db
docker compose -f compose.yml up -d steve-db steve csms
docker compose -f compose.yml logs -f steve | grep -E 'Started SteveApplication|ERROR'   # ~30 с, затем Ctrl+C
```

После — заново шаг 7 (heartbeat, станции) и перезапуск станций.
