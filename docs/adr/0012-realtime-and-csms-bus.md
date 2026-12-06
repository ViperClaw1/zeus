# ADR-0012: Realtime для клиентов и шина API ↔ CSMS

- **Статус:** Accepted
- **Дата:** Д1
- **Авторы:** B

## Решение

- **API ↔ CSMS:** Redis Streams `ocpp.events`, `ocpp.commands`, `ocpp.command-results` с consumer groups. Сообщения — JSON по схемам в `backend/libs/ocpp-contracts` (zod), поле `correlationId`, `stationId`, `occurredAt`.
- **API → клиенты:** WebSocket (NestJS Gateway на `ws`), каналы `session:{id}`, `stations` (статусы), `support:{ticketId}`. Авторизация — JWT в первом сообщении. Масштабирование — Redis pub/sub adapter.
- Клиент переподключается с экспоненциальной задержкой и после реконнекта запрашивает снимок состояния по REST.

## Последствия

- CSMS заменяем (ADR-0005), API о реализации CSMS не знает.
- Все события идемпотентны по `(stationId, transactionId, seq)`.
