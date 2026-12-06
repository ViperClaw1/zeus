# ADR-0004: Backend на NestJS + PostgreSQL + Redis

- **Статус:** Accepted
- **Дата:** Д1
- **Авторы:** B

## Контекст

Нужны REST + WebSocket, фоновые задачи с ретраями (платежи, чеки, push), строгая типизация денег и статусов. CSMS-кандидаты (CitrineOS) и OCPP-библиотеки (`ocpp-rpc`) — на TypeScript.

## Решение

Node.js 22 LTS, TypeScript (strict), NestJS (модули по доменам), Prisma ORM, PostgreSQL 16, Redis 7, BullMQ для очередей. Валидация — class-validator, OpenAPI — из `docs/specs/api/openapi.yaml` (контракт первичен, ADR-0006).

## Рассмотренные варианты

| Вариант | Плюсы | Минусы |
| --- | --- | --- |
| NestJS | Структура модулей, DI, WebSocket gateway, один язык с CSMS | Многословность |
| Go | Производительность | Нет готового CSMS на том же языке, медленнее старт |
| Python (FastAPI + mobilityhouse/ocpp) | Хорошая OCPP-библиотека | Второй язык рядом с CitrineOS |

## Последствия

- Доменные модули: `auth`, `users`, `stations`, `sessions`, `wallet`, `payments`, `fiscal`, `partners`, `admin`, `support`, `media`, `cameras`, `led`, `notifications`.
- Деньги — `bigint` в тиынах, никаких `number` для сумм.
