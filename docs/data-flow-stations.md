# Поток данных: статусы станций

Как статус коннектора доходит от станции (или симулятора) до карты в мобильном приложении. Состояние на Н4: живых обновлений по WebSocket нет (Н6), клиент видит новый статус при следующем `GET /stations`.

## Граф

```mermaid
flowchart LR
  SIM["Станция / ocpp-sim<br/>(OCPP 1.6J)"] -- "WebSocket<br/>BootNotification, Heartbeat,<br/>StatusNotification" --> STEVE["SteVe<br/>(OCPP-сервер)"]
  STEVE --> SDB[("MariaDB SteVe")]

  subgraph CSMS["CSMS-адаптер (backend/csms)"]
    POLL["tick() каждые CSMS_POLL_MS<br/>(по умолчанию 2 с)"]
    DIFF["diff(prev, snapshot)"]
  end

  STEVE -- "REST /steve/api/v1<br/>(Basic Auth)" --> POLL
  SDB -- "read-only" --> POLL
  POLL --> DIFF

  subgraph REDIS["Redis"]
    EV[["Stream ocpp.events"]]
    ST[("csms:state:*<br/>(прошлый снимок)")]
    ALIVE[("csms:alive<br/>TTL 120 с")]
  end

  DIFF -- "MULTI: XADD событий<br/>+ новое состояние" --> EV
  DIFF --> ST
  POLL -- "SET после каждого<br/>успешного опроса" --> ALIVE

  subgraph API["API (backend/api)"]
    CONS["StationEventsConsumer<br/>XREADGROUP, группа api"]
    SVC["StationsService.live()"]
  end

  EV -- "события" --> CONS
  CONS -- "setOnline / setConnectorStatus,<br/>затем XACK" --> PG[("PostgreSQL<br/>Station, Connector")]
  PG --> SVC
  ALIVE -- "ключа нет → все offline" --> SVC

  APP["Мобильное приложение<br/>(карта 2ГИС)"] -- "GET /v1/stations<br/>(JWT)" --> SVC
  SVC -- "статусы коннекторов,<br/>availableConnectors" --> APP
```

## Шаги

1. **Станция → SteVe.** Станция (в dev — `tools/ocpp-sim`) держит WebSocket с SteVe и шлёт `StatusNotification` при каждой смене статуса коннектора.
2. **SteVe → адаптер.** Адаптер раз в `CSMS_POLL_MS` (2 с) читает снимок: подключённые станции и статусы коннекторов (REST API SteVe + его БД, только чтение).
3. **Адаптер → Redis.** Снимок сравнивается с прошлым (`csms:state:*`). Разница публикуется событиями в `ocpp.events` одной транзакцией вместе с новым состоянием. После каждого успешного опроса адаптер обновляет `csms:alive` (TTL 120 с).
4. **Redis → API.** `StationEventsConsumer` читает поток в группе `api`, пишет статус в PostgreSQL и только после этого подтверждает событие (`XACK`). OCPP-статусы сводятся к статусам API (`Charging` → `charging`, `Preparing`/`Suspended*`/`Finishing`/`Reserved` → `occupied` и т. д.).
5. **API → приложение.** `GET /v1/stations` отдаёт статусы из БД. Если ключа `csms:alive` нет (адаптер не опрашивал SteVe больше 2 минут), все станции отдаются как `offline` — правило двух минут.

API никогда не обращается к станциям напрямую — только через Redis Streams (ADR-0012).

## Задержки

| Участок | Время |
| --- | --- |
| Станция → SteVe | мгновенно |
| SteVe → `ocpp.events` | до 2 с (интервал опроса) |
| `ocpp.events` → PostgreSQL | доли секунды |
| PostgreSQL → карта | при следующем запросе (hot restart / повторный вход на экран) |
| Адаптер остановлен → станции серые | до 120 с (TTL `csms:alive`) |

## Что должно быть запущено в dev

`infra/compose/dev.yml` (Postgres, Redis, SteVe), `pnpm --filter csms start`, `pnpm --filter api start:dev`, симулятор, `adb reverse tcp:3000 tcp:3000` для телефона. Без адаптера все станции серые.
