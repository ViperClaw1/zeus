# ADR-0012: Realtime для клиентов и шина API ↔ CSMS

- **Статус:** Accepted
- **Дата:** Д1
- **Авторы:** B

## Решение

- **API ↔ CSMS:** Redis Streams `ocpp.events`, `ocpp.commands`, `ocpp.command-results` с consumer groups. Сообщения — JSON по схемам в `backend/libs/ocpp-contracts` (zod), поле `correlationId`, `stationId`, `occurredAt`.
- **API → клиенты:** WebSocket на `ws`, пути `/v1/ws/stations` (статусы), `/v1/ws/sessions/{id}`, `/v1/ws/support/{ticketId}`. Авторизация — JWT в первом сообщении. Масштабирование — Redis pub/sub. (Уточнено в Н5: пакет `ws` прямо на HTTP-сервере Nest вместо NestJS Gateway — gateway для пары путей ничего не добавляет; протокол — в spec stations-map.)
- Клиент переподключается с экспоненциальной задержкой и после реконнекта запрашивает снимок состояния по REST.

## Последствия

- CSMS заменяем (ADR-0005), API о реализации CSMS не знает.
- Все события идемпотентны по `(stationId, transactionId, seq)`.
