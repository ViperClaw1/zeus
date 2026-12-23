# ZEUS — архитектура

> Статус: принята · Решения — в [ADR](adr/README.md) · Функциональные требования — в [спеках](specs/README.md)

## 1. Контекст

ZEUS — сеть зарядных станций для электромобилей в Алматы. Система обслуживает три типа пользователей:

| Роль | Интерфейс | Что делает |
| --- | --- | --- |
| Клиент | Мобильное приложение, режим клиента | Находит станцию, заряжает, платит, видит историю, пишет в поддержку |
| Партнёр (владелец площадки) | То же приложение, режим партнёра (отдельный вход) | Видит только свои станции: статусы, сессии, доход, выплаты; перезагружает станцию |
| Администратор (2–3 человека) | Веб-админка | Станции, пользователи, тарифы, финансы, камеры, LED, поддержка |

## 2. Компоненты

```mermaid
flowchart TB
  subgraph Clients["Flutter · один код на Dart"]
    APP["Мобильное приложение<br/>iOS / Android<br/>роли: client, partner"]
    ADM["Веб-админка<br/>Flutter Web"]
  end

  subgraph Backend["Backend · сервер в РК"]
    API["API (NestJS)<br/>REST + WebSocket"]
    WRK["Воркеры (BullMQ)<br/>платежи, чеки, начисления, push"]
    CSMS["CSMS: SteVe + адаптер<br/>OCPP 1.6J"]
    VID["Видеошлюз<br/>MediaMTX"]
    PG[("PostgreSQL 16")]
    MDB[("MariaDB 11.8<br/>только для SteVe")]
    RD[("Redis 7<br/>кэш, очереди, streams")]
    S3[("S3-совместимое<br/>хранилище")]
  end

  subgraph External["Внешние системы"]
    ST["Станции ZEUS<br/>OCPP по WebSocket"]
    NVR["Видеорегистраторы<br/>RTSP"]
    LED["Облако LED-контроллеров"]
    KASPI["Kaspi"]
    ACQ["Банк-эквайер"]
    WK["Webkassa / ОФД"]
    SMS["SMS-шлюз"]
    PUSH["FCM / APNs"]
    GIS["2ГИС SDK"]
  end

  APP -- HTTPS / WSS --> API
  ADM -- HTTPS / WSS --> API
  ADM -- WebRTC / HLS --> VID
  APP -. карта .-> GIS
  API <--> PG
  API <--> RD
  API --> S3
  WRK <--> RD
  WRK <--> PG
  CSMS <-- события / команды --> RD
  CSMS <--> MDB
  ST <-- OCPP 1.6J --> CSMS
  VID <-- RTSP --> NVR
  WRK --> LED
  WRK --> KASPI
  WRK --> ACQ
  WRK --> WK
  WRK --> SMS
  WRK --> PUSH
  KASPI -- check / pay --> API
```

### 2.1 Ответственность компонентов

| Компонент | Отвечает за | Не отвечает за |
| --- | --- | --- |
| **API** | Авторизация и роли, справочники, сессии зарядки (бизнес-уровень), кошелёк, доли партнёров, админ-операции, realtime для клиентов, аудит | Протокол OCPP, долгие внешние вызовы |
| **Воркеры** | Внешние интеграции с ретраями: эквайер, Webkassa, SMS, push, LED; начисления партнёрам; агрегаты. Пока `backend/workers` нет, очередь `push` обрабатывает воркер BullMQ в процессе API ([notifications](specs/notifications.md)) | Синхронные ответы клиенту |
| **CSMS** | SteVe: соединения станций, OCPP-сообщения, транзакции на уровне станции. Адаптер `backend/csms`: события из MariaDB SteVe → `ocpp.events`, команды `ocpp.commands` → REST SteVe, дедупликация | Деньги, пользователи, тарифы |
| **Видеошлюз** | Перевод RTSP с NVR в WebRTC/HLS, выдача потока по токену | Хранение архива (архив — на NVR) |

### 2.2 Связь API ↔ CSMS

CSMS и API общаются через Redis Streams (ADR-0012):

- `ocpp.events` — CSMS публикует: `StationConnected`, `StationDisconnected`, `ConnectorStatusChanged`, `TransactionStarted`, `MeterValuesReceived`, `TransactionStopped`.
- `ocpp.commands` — API публикует: `RemoteStart`, `RemoteStop`, `Reset`, `UnlockConnector`; CSMS отвечает в `ocpp.command-results` с `correlationId`.
- `ResendState` в `ocpp.commands` — не команда станции, а просьба к адаптеру: опубликовать связь и статусы коннекторов станции заново. API шлёт её после создания и правки станции в админке: события станции, которой ещё не было в базе, он отбросил, а адаптер публикует только изменения. Ответа и срока годности у неё нет; просьба хранится в Redis до опроса, который её выполнил.

Команды (Н5): адаптер читает `ocpp.commands` группой `csms` и отвечает в `ocpp.command-results` тем же `correlationId`: `Accepted`/`Rejected` — ответ станции, `Failed` — команда до станции не дошла (SteVe ответил 400, таймаут 30 с, команда старше 60 с — `expired`). Перед `RemoteStartTransaction` адаптер сам регистрирует `idTag` в SteVe (`maxActiveTransactionCount = 1`), API о тегах SteVe не знает. Тег — на сессию: из него API однозначно находит сессию по `TransactionStarted`, и SteVe не даст запустить по нему вторую транзакцию.

После каждого `StationConnected` адаптер отправляет станции `TriggerMessage(StatusNotification)`: не все станции сами присылают статусы коннекторов после реконнекта, и без этого в API остались бы статусы до обрыва. Внутри одного опроса события транзакций публикуются раньше статусов — так поток повторяет порядок на станции (StartTransaction, затем `Charging`).

«Зависшее» соединение (сокет открыт, но станция молчит — полуоткрытый TCP, зависшая прошивка) адаптер считает офлайн: станция из `/statistics/connected`, от которой 2 × интервал из `settings.heartbeat_interval_in_seconds` + 30 с не было ни Heartbeat (`charge_box.last_heartbeat_timestamp`), ни StatusNotification, ни MeterValues, публикуется как `StationDisconnected`. Любое сообщение — признак жизни: после перезапуска SteVe станция сразу шлёт статусы и показания, а Heartbeat — только через интервал. Станция без единого Heartbeat (только что загрузилась) считается живой. Интервал SteVe отдаёт станции в BootNotification; у нас он 60 с (по умолчанию SteVe — 4 ч, тогда зависание обнаружится только через ~8 ч).

CSMS — SteVe 3.15.0 без изменений исходного кода (ADR-0005). Push-событий у SteVe нет, поэтому адаптер раз в 1–2 с опрашивает SteVe и публикует только изменения: подключения — через REST `/statistics/connected`, статусы коннекторов с кодами ошибок производителя — снимком из MariaDB, транзакции и показания — из таблиц MariaDB по курсору (пользователь `csms_ro` только на чтение). Последнее опубликованное состояние хранится в Redis и пишется в одной транзакции с событиями. Адаптер отбрасывает повторные MeterValues по `(stationId, transactionId, timestamp)`; команды отправляет в REST API SteVe с таймаутом 30 с. Версия SteVe зафиксирована: адаптер зависит от схемы его БД, обновление — только с зелёным `ocpp-sim.yml`.

API читает `ocpp.events` группой `api` (`backend/api/src/stations`): подключения → `stations.online`, статусы → `connectors.status`, события транзакций → `charging_sessions` (`backend/api/src/sessions`). Каждое событие задаёт абсолютное состояние, поэтому повторная доставка безвредна; подтверждение (`XACK`) — после записи в БД. Схему событий API повторяет у себя (`station-events.ts`): библиотека контрактов отдаёт TS-исходники, а API собирается `tsc` в CommonJS.

CSMS можно заменить (SteVe ↔ CitrineOS ↔ свой на `ocpp-rpc`), не трогая API: меняется только адаптер.

## 3. Репозиторий

Монорепозиторий (ADR-0001):

```text
zeus/
├── apps/
│   ├── mobile/                 # Flutter: iOS + Android, роли client/partner
│   └── admin/                  # Flutter Web: админка
├── packages/
│   ├── zeus_ui/                # дизайн-система: токены, компоненты
│   ├── zeus_core/              # модели (freezed), auth, конфиг, ошибки
│   └── zeus_api/               # сгенерированный клиент OpenAPI (dio) — не редактировать руками
├── backend/
│   ├── api/                    # NestJS: REST + WS, модули по доменам
│   ├── workers/                # BullMQ-воркеры
│   ├── csms/                   # адаптер SteVe ↔ Redis Streams + конфиг
│   └── libs/                   # общие: ledger, ocpp-contracts, observability
├── infra/
│   ├── docker/                 # Dockerfile'ы
│   ├── compose/                # docker-compose: dev, staging, prod
│   ├── mediamtx/               # конфиг видеошлюза
│   └── monitoring/             # Prometheus, Grafana, алерты
├── tools/
│   └── ocpp-sim/               # виртуальная станция OCPP 1.6J и сценарии для CI
├── docs/
│   ├── implementation_plan.md
│   ├── architecture.md
│   ├── adr/                    # архитектурные решения
│   ├── specs/                  # функциональные спеки + api/openapi.yaml
│   └── runbooks/               # эксплуатация: деплой, инциденты, бэкапы
├── .claude/                    # skills и настройки Claude Code
├── .cursor/rules/              # правила Cursor
├── .github/workflows/          # CI, см. docs/ci.md
├── CLAUDE.md                   # инструкции для AI-агентов (корень)
├── AGENTS.md                   # то же для других агентов (ссылка на CLAUDE.md)
├── melos.yaml                  # Flutter-воркспейс
├── pnpm-workspace.yaml         # backend-воркспейс
└── codemagic.yaml              # iOS-сборки
```

## 4. Стек

| Слой | Технологии | ADR |
| --- | --- | --- |
| Мобайл и админка | Flutter (stable), Dart 3, Riverpod 2, go_router, dio, freezed + json_serializable, melos; `flutter_svg` — иконки и логотип из Figma в `zeus_ui`; `web_socket_channel` — realtime `/v1/ws/*` | 0002, 0003, 0011 |
| Карта | `dgis_mobile_sdk` (2ГИС Mobile SDK), «Открыть в 2ГИС» по deeplink; `geolocator` — разрешение и позиция для «ближайшей станции» (синюю точку рисует сам SDK) | — |
| QR, push | `mobile_scanner` (распознавание на устройстве), `image_picker` — QR с фото из галереи; `firebase_messaging` | — |
| Backend | Node.js 22 LTS, TypeScript, NestJS, Prisma, class-validator, BullMQ | 0004 |
| Данные | PostgreSQL 16, Redis 7, S3-совместимое хранилище | 0004, 0008 |
| CSMS | SteVe 3.15.0 (Java 25) + MariaDB 11.8, адаптер на TypeScript | 0005 |
| Realtime | WebSocket (`ws` на HTTP-сервере Nest), Redis pub/sub для масштабирования | 0012 |
| Платежи | Kaspi (протокол поставщика), эквайер (токенизация), Webkassa | 0007 |
| Видео | MediaMTX (RTSP → WebRTC/HLS) | 0009 |
| LED | облачный API производителя контроллеров | 0010 |
| Контракт | OpenAPI 3.1, Spectral, openapi-generator (dart-dio) | 0006 |
| Инфраструктура | Docker Compose на VPS в РК, Caddy (TLS), GHCR | 0008 |
| Наблюдаемость | Sentry, Prometheus, Grafana, Loki | — |
| CI/CD | GitHub Actions, Codemagic (iOS) | 0013 |

## 5. Модель данных (ядро)

```mermaid
erDiagram
  USER ||--o{ VEHICLE : has
  USER ||--o| WALLET : owns
  WALLET ||--o{ LEDGER_ENTRY : records
  PARTNER ||--o{ STATION : owns
  PARTNER ||--o{ PARTNER_ACCRUAL : earns
  STATION ||--o{ CONNECTOR : has
  STATION ||--o{ CAMERA : has
  STATION ||--o{ LED_SCREEN : has
  CONNECTOR ||--o{ CHARGING_SESSION : serves
  TARIFF ||--o{ CONNECTOR : prices
  USER ||--o{ CHARGING_SESSION : starts
  CHARGING_SESSION ||--o{ METER_SAMPLE : logs
  CHARGING_SESSION ||--o| PAYMENT_HOLD : reserves
  CHARGING_SESSION ||--o| FISCAL_RECEIPT : produces
  CHARGING_SESSION ||--o| PARTNER_ACCRUAL : creates
  USER ||--o{ SUPPORT_TICKET : opens
  SUPPORT_TICKET ||--o{ SUPPORT_MESSAGE : contains
```

Ключевые правила:

- **Деньги** хранятся в тиынах (`bigint`), валюта `KZT`. Баланс кошелька — сумма проводок, а не поле (ADR-0007).
- **Сессия зарядки** имеет конечный автомат: `pending → authorized → charging → stopping → completed | failed`. Переходы только через доменный сервис; каждый переход — запись в `session_events`.
- **Партнёрский доступ** — фильтр по `partner_id` на уровне репозитория, проверяется e2e-тестом на каждый эндпоинт партнёра.

## 6. Ключевые потоки

### 6.1 Зарядка с оплатой из кошелька

```mermaid
sequenceDiagram
  autonumber
  participant App as Приложение
  participant API
  participant RD as Redis Streams
  participant CSMS
  participant ST as Станция
  participant W as Воркеры

  App->>API: POST /sessions {connectorId}
  API->>API: проверка баланса (> 100 ₸)
  API->>RD: ocpp.commands RemoteStart
  RD->>CSMS: RemoteStart
  CSMS->>ST: RemoteStartTransaction
  ST-->>CSMS: Accepted
  ST->>CSMS: StartTransaction
  CSMS->>RD: TransactionStarted
  RD->>API: TransactionStarted → session.charging
  API-->>App: WS session.update
  loop каждые N секунд
    ST->>CSMS: MeterValues
    CSMS->>RD: MeterValuesReceived
    RD->>API: пересчёт суммы
    API-->>App: WS session.update (кВт, кВт·ч, ₸, SoC)
  end
  App->>API: POST /sessions/{id}/stop
  API->>RD: RemoteStop
  ST->>CSMS: StopTransaction
  CSMS->>RD: TransactionStopped
  RD->>API: финализация: списание с баланса по факту
  API->>W: job fiscal-receipt, partner-accrual, push
  W-->>App: push «Зарядка завершена»
```

### 6.2 Пополнение через Kaspi

Kaspi вызывает наш endpoint по протоколу поставщика:

1. `GET /payments/kaspi?command=check&account=<walletId>&...` — проверка существования счёта.
2. `GET /payments/kaspi?command=pay&txn_id=...&sum=...` — зачисление. Обработчик **идемпотентен** по `txn_id`, отвечает в пределах 15 с, проводка в ledger + job на чек Webkassa.

### 6.3 Камеры

Админка запрашивает `POST /admin/cameras/{id}/stream-token` → API выдаёт короткоживущий токен → браузер открывает WebRTC/HLS у MediaMTX, который проверяет токен через `authHTTPAddress` API. Архив: API проксирует запрос воспроизведения к NVR по интервалу времени.

## 7. Окружения

| Окружение | Где | Данные | Деплой |
| --- | --- | --- | --- |
| `dev` | локально, Docker Compose | сиды + симулятор станций | вручную |
| `staging` | VPS в РК | тестовые, симулятор + тестовая станция | автоматически из `main` |
| `prod` | VPS в РК | боевые | по тегу `v*` с ручным подтверждением |

Мобильные флейворы `dev | staging | prod` смотрят в соответствующие API. На Android это три приложения рядом (`kz.zeus.app.dev`, `.staging`, `kz.zeus.app`); на iOS одно приложение `kz.zeus.app`, и API выбирает только точка входа `lib/main_<env>.dart` ([runbook](runbooks/ios-testflight.md)). Секреты — в GitHub Environments и Codemagic, не в репозитории.

## 8. Безопасность и соответствие

- Персональные данные граждан РК хранятся на серверах в Казахстане (закон о персональных данных) — ADR-0008.
- JWT access (15 мин, `JWT_ACCESS_SECRET`) + refresh (30 дней, ротация): refresh — непрозрачная случайная строка, в БД хранится её sha256; повторное использование отозванного refresh отзывает всю цепочку. Отдельный секрет для refresh не нужен. В мобильном приложении refresh в secure storage; в админке — только в httpOnly cookie `zeus_rt` (`Secure; SameSite=Strict`), JS его не видит; запросы по cookie принимаются только с `Origin` из `CORS_ORIGINS` или своего (ADR-0015).
- OTP: 6 цифр, TTL 3 мин, ≤ 5 попыток, rate-limit по номеру и IP.
- Станции: OCPP Security Profile 1 (Basic Auth + TLS) минимум; профиль 2 — если поддерживают станции.
- Админка: только роль `admin`, журнал аудита всех изменяющих операций.
- Платёжные данные карт не хранятся: только токен эквайера.
- Зависимости и секреты сканируются в CI (gitleaks, dependency-review, Trivy).

## 9. Наблюдаемость

- Sentry: мобайл, админка, API, воркеры, CSMS. Sentry вне РК, поэтому только ошибки, без трассировки и без персональных данных. Бэкенд (2026-12-16; API — `backend/api/src/common/sentry.ts`, CSMS — `backend/csms/src/sentry.ts`):
  - в Sentry уходит каждый `logger.error` API (5xx, потребители стримов, фоновые задачи), ошибки опроса SteVe и команд CSMS, падения процессов;
  - не уходят: тела запросов, заголовки, cookie, IP, query-строки (от запроса — метод и путь), логи консоли в хлебных крошках; от пользователя — только `id`;
  - в каждой строке события маскируются телефоны (`+7…`, `+996…`), email, JWT и Bearer-токены, IBAN, БИН/ИИН/ИНН;
  - одна и та же ошибка — не чаще раза в 10 мин (мёртвый Redis или SteVe не сжигают квоту);
  - `SENTRY_DSN` пуст — отправки нет (dev, тесты). Настройка — [deploy](runbooks/deploy.md).
- Prometheus + Grafana + Alertmanager на том же VPS (2026-12-18, ADR-0017; конфиги — `infra/monitoring`, [runbook](runbooks/monitoring.md)):
  - метрики API (порт `9464`, считаются при опросе): станции по состояниям, время офлайна станции, активные сессии, сумма всех проводок ledger, необработанные записи в `ocpp.*`;
  - метрики CSMS (порт `8181`): время последнего опроса SteVe, ошибки, результаты команд OCPP;
  - сервер и время последнего бэкапа — node-exporter;
  - порты метрик и Prometheus доступны только внутри сети compose, Grafana — через SSH-туннель.
- Алерты в Telegram: станция офлайн > 5 мин, сверка ledger ≠ 0, очереди, ошибки команд OCPP, падение сервисов и CSMS, нет бэкапа, диск и память. Telegram вне РК: в тексте только номера станций и числа, без персональных данных.
- Добавить вместе с платежами: длительность ответов Kaspi, ошибка оплаты > 3 подряд, очередь чеков > 50.

## 10. Документация и процесс

| Что | Где | Когда обновлять |
| --- | --- | --- |
| Решение, влияющее на архитектуру/стек | `docs/adr/NNNN-*.md` | до реализации |
| Поведение фичи | `docs/specs/*.md` | до начала фичи, с изменением API |
| Контракт API | `docs/specs/api/openapi.yaml` | в том же PR, что и реализация |
| Эксплуатация | `docs/runbooks/*.md` | при изменении деплоя/инфраструктуры |
| Правила для AI-агентов | `CLAUDE.md`, `.claude/skills`, `.cursor/rules` | при изменении конвенций |
