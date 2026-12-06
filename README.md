# ZEUS

Сеть зарядных станций для электромобилей в Алматы: мобильное приложение для водителей и партнеров, веб-админка и серверная часть, управляющая станциями по OCPP.

|            |                                                                                                              |
| ---------- | ------------------------------------------------------------------------------------------------------------ |
| Продукты   | Мобильное приложение iOS/Android (роли «клиент» и «партнер»), веб-админка (Flutter Web), бэкенд (API + CSMS) |
| Интеграции | Станции OCPP 1.6J, Kaspi, банк-эквайер, Webkassa/ОФД, 2ГИС, SMS, FCM/APNs, СБ-камеры (RTSP), LED-контроллеры |
| Срок MVP   | 14 недель × 40 ч, гейты приемки Д10 · Д30 · Д52 · Д70 · Д86 · Д100                                           |
| Команда    | F — Flutter (548 ч), B — Backend/DevOps (560 ч)                                                              |
| Статус     | План и архитектура согласованы, разработка — по [implementation_plan.md](docs/implementation_plan.md)        |

**Что умеет:**

- **Клиент** — вход по SMS, карта станций (2ГИС), фильтры по разъему и мощности, старт зарядки по QR, прогресс в реальном времени, кошелек с пополнением через Kaspi и карту, фискальные чеки, история, чат поддержки, push.
- **Партнер** (то же приложение, отдельный вход) — свои станции, статусы, выручка и доля, выплаты, отчеты в Excel.
- **Админ** (веб, 2–3 пользователя) — станции и удаленные команды, тарифы, пользователи, финансы и ручные возвраты, техподдержка, СБ-камеры (live и архив с NVR), LED-экраны (плейлист, расписание).

## Architecture

```mermaid
flowchart LR
  subgraph Clients["Flutter · один Dart-код"]
    APP["Мобильное приложение<br/>client / partner"]
    ADM["Веб-админка"]
  end
  subgraph Server["Сервер в РК · Docker Compose"]
    API["API · NestJS<br/>REST + WebSocket"]
    WRK["Воркеры · BullMQ"]
    CSMS["CSMS · OCPP 1.6J"]
    VID["MediaMTX"]
    PG[("PostgreSQL 16")]
    RD[("Redis 7.2<br/>очереди, streams")]
  end
  ST["Станции"] <-- OCPP / WSS --> CSMS
  APP & ADM -- HTTPS / WSS --> API
  ADM -- WebRTC / HLS --> VID
  VID <-- RTSP --> NVR["NVR, камеры"]
  API <--> PG
  API <--> RD
  CSMS <-- ocpp.events / ocpp.commands --> RD
  WRK <--> RD
  WRK --> EXT["Kaspi, эквайер, Webkassa,<br/>SMS, FCM/APNs, LED-облако"]
  EXT -- Kaspi check / pay --> API
```

- **Один Flutter-код** на мобильное приложение и веб-админку: общий UI-кит (`zeus_ui`), модели и авторизация (`zeus_core`), API-клиент, сгенерированный из OpenAPI (`zeus_api`).
- **API** — бизнес-логика, роли, кошелек, доли партнеров, чат, админские операции. **Воркеры** — все, что ходит во внешние системы (платежи, чеки, SMS, push, LED), с ретраями и идемпотентностью.
- **CSMS** держит WebSocket-соединения со станциями. С API общается только через Redis Streams — падение одной стороны не роняет другую.
- **Деньги** — двойная запись (ledger) в целых тиынах; баланс = сумма проводок.

Подробно: [docs/architecture.md](docs/architecture.md) — компоненты, модель данных, потоки зарядки и оплаты, окружения, безопасность, наблюдаемость.

```text
apps/mobile          Flutter: клиент + партнер
apps/admin           Flutter Web: админка
packages/            zeus_ui · zeus_core · zeus_api (generated)
backend/api          NestJS API
backend/workers      BullMQ-воркеры
backend/csms         CSMS (OCPP 1.6J)
backend/libs/        ledger · ocpp-contracts · observability
infra/               compose · docker · mediamtx · monitoring
tools/ocpp-sim       симулятор станций для CI
docs/                план, архитектура, ADR, спеки, runbooks
```

## Key engineering decisions

| Решение                                              | Почему                                                                        | ADR                                               |
| ---------------------------------------------------- | ----------------------------------------------------------------------------- | ------------------------------------------------- |
| Монорепо: Flutter (melos) + Node (pnpm)              | Одно изменение API = один PR с контрактом, бэкендом и клиентом                | [0001](docs/adr/0001-monorepo.md)                 |
| Flutter и для мобайла, и для админки                 | Один разработчик на фронт, общий UI-кит и API-клиент                          | [0002](docs/adr/0002-flutter-mobile-and-admin.md) |
| Одно приложение с ролями client/partner              | Одна сборка, один релиз в сторах, общая карта и станции                       | [0003](docs/adr/0003-single-app-with-roles.md)    |
| NestJS + PostgreSQL + Redis                          | Типизация, модульность, транзакции для денег, очереди и шина в одном Redis    | [0004](docs/adr/0004-backend-stack.md)            |
| CSMS на open-source (CitrineOS или SteVe)            | Готовая реализация протокола вместо своей с нуля; выбор — по спайку в Н1      | [0005](docs/adr/0005-csms-open-source-base.md)    |
| Contract-first OpenAPI                               | Клиент генерируется, расхождение фронта и бэка ловит CI                       | [0006](docs/adr/0006-openapi-contract-first.md)   |
| Ledger, тиыны, идемпотентность                       | Нет float-денег, повторный колбэк Kaspi не зачисляет дважды, сверка за минуты | [0007](docs/adr/0007-wallet-ledger.md)            |
| Хостинг в Казахстане                                 | Закон о персональных данных РК, низкая задержка до станций                    | [0008](docs/adr/0008-hosting-kazakhstan.md)       |
| Камеры через MediaMTX, архив на NVR                  | RTSP → WebRTC/HLS без своего видеосервера и хранилища                         | [0009](docs/adr/0009-video-mediamtx.md)           |
| LED через облако производителя, только админка       | Без своего протокола контроллеров; у партнеров LED нет                        | [0010](docs/adr/0010-led-vendor-cloud.md)         |
| Riverpod + feature-first во Flutter                  | Предсказуемое состояние, тестируемость, одинаковая структура фич              | [0011](docs/adr/0011-flutter-architecture.md)     |
| Redis Streams между API и CSMS, WebSocket к клиентам | Развязка, повтор команд, live-прогресс зарядки                                | [0012](docs/adr/0012-realtime-and-csms-bus.md)    |
| iOS-сборки в Codemagic                               | В команде нет macOS                                                           | [0013](docs/adr/0013-ios-builds-codemagic.md)     |

## Quick start

**Нужно:** Flutter (stable) + Dart 3.5+, Node 22, pnpm 9, Docker, JDK 17 (Android). iOS собирается в Codemagic.

```bash
git clone <repo-url> zeus && cd zeus
cp .env.example .env                              # заполнить ключи для dev

# Инфраструктура: PostgreSQL, Redis (+ MediaMTX: --profile video)
docker compose -f infra/compose/dev.yml up -d

# Бэкенд
pnpm install
pnpm --filter api exec prisma migrate dev
pnpm --filter api start:dev                       # API на :3000
pnpm --filter csms start:dev                      # CSMS на :8180 (ws://localhost:8180/ocpp)
pnpm --filter workers start:dev

# Flutter
dart pub global activate melos
melos bootstrap
melos run gen                                     # build_runner + zeus_api из OpenAPI
cd apps/mobile && flutter run --flavor staging -t lib/main_staging.dart --dart-define=DGIS_KEY=<key>
cd apps/admin  && flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000

# Виртуальная станция вместо реальной
pnpm --filter ocpp-sim start -- --station SIM-001 --connectors 2
```

В dev `OTP_TEST_MODE=true`: код из SMS — `0000`.

**Проверки перед push** (то же, что в CI):

```bash
melos run format:check && melos run analyze && melos run test
pnpm -r lint && pnpm -r typecheck && pnpm -r test
npx @stoplight/spectral-cli lint docs/specs/api/openapi.yaml
```

Правила работы — [CONTRIBUTING.md](CONTRIBUTING.md). AI-агенты (Claude Code, Cursor) читают [CLAUDE.md](CLAUDE.md), skills в `.claude/skills/`, правила в `.cursor/rules/`.

## Documentation

| Документ                                              | Что внутри                                                                |
| ----------------------------------------------------- | ------------------------------------------------------------------------- |
| [implementation_plan.md](docs/implementation_plan.md) | Фазы, задачи по неделям, часы F/B, гейты, зависимости от заказчика, риски |
| [architecture.md](docs/architecture.md)               | Компоненты, стек, модель данных, ключевые потоки, окружения, безопасность |
| [adr/](docs/adr/README.md)                            | 13 архитектурных решений и шаблон нового                                  |
| [specs/](docs/specs/README.md)                        | 10 спецификаций фич с критериями приемки и часами                         |
| [specs/api/openapi.yaml](docs/specs/api/openapi.yaml) | Контракт API — единственный источник правды                               |
| [runbooks/](docs/runbooks/README.md)                  | Деплой и откат, станция офлайн, сверка платежей, бэкапы, релиз в сторы    |
| [ci.md](docs/ci.md)                                   | Проверки на PR, доставка, секреты                                         |
| [CONTRIBUTING.md](CONTRIBUTING.md)                    | Ветки, коммиты, PR, ревью                                                 |

## Results

Проект в разработке. Что считается результатом на Д100 (критерии приемки — в спеках):

- Приложение опубликовано в App Store и Google Play, веб-админка — на домене заказчика.
- Реальная станция ZEUS проходит полный цикл: QR → старт → live-прогресс → стоп → списание с кошелька → фискальный чек.
- Пополнение через Kaspi и картой; повторные колбэки не дублируют зачисления; ledger сходится с выписками.
- Партнер видит только свои станции, выручку и долю; админ управляет станциями, тарифами, возвратами, камерами и LED.
- Пилот на станциях заказчика без критичных ошибок; мониторинг, алерты и бэкапы работают; доступы и документация переданы.

## Known limitations & next steps

**Согласованные упрощения MVP** (это требования, не недоработки; [план §7](docs/implementation_plan.md#7-согласованные-упрощения)):

- CSMS на open-source, OCPP 1.6J; OCPP 2.0.1 — позже.
- Камеры: архив остается на NVR, из тревог только «нет сигнала», без видеоаналитики.
- LED: только в админке, через облако производителя, без графиков показов.
- Возвраты — вручную из админки; выплаты партнерам переводит бухгалтерия.
- Маршрут — кнопкой «Открыть в 2ГИС»; отчеты партнера в Excel; один сервер; базовый нагрузочный тест.

**Открытые вопросы:** выбор CSMS по итогам спайка (ADR-0005 — `Proposed`); спеки камер и LED в статусе `Draft` до получения API/моделей оборудования; ответы заказчика по эквайеру, ОФД и юрлицу для сторов.

**После Д100** (отдельная оценка): видеоаналитика, графики показов LED, Live Activity (iOS), автоматические возвраты и выплаты, OCPP 2.0.1, бронирование коннектора.

## Further reading

- [OCPP 1.6J](https://openchargealliance.org/protocols/open-charge-point-protocol/) — Open Charge Alliance
- [CitrineOS](https://citrineos.github.io/) · [SteVe](https://github.com/steve-community/steve) — кандидаты для CSMS
- [MediaMTX](https://github.com/bluenviron/mediamtx) — видеошлюз RTSP → WebRTC/HLS
- [2GIS SDK](https://docs.2gis.com/) · [Webkassa](https://webkassa.kz/)
- [Riverpod](https://riverpod.dev/) · [melos](https://melos.invertase.dev/) · [NestJS](https://docs.nestjs.com/) · [Prisma](https://www.prisma.io/docs)
- [ADR](https://adr.github.io/) — формат архитектурных решений

## Licence

Проприетарное ПО, все права защищены — см. [LICENSE](LICENSE). Использование, копирование и распространение — только по письменному договору с правообладателем.

Сторонние компоненты распространяются на условиях своих лицензий — [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Copyright

© 2026 ZEUS Energy. Все права защищены.

Разработка: команда F (Flutter) и B (Backend/DevOps) по договору с ZEUS Energy. Исключительные права на код, документацию и артефакты сборки переходят заказчику в объеме и сроки, установленные договором.
