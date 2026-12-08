# Third-party notices

Код ZEUS — проприетарный ([LICENSE](LICENSE)). Сторонние компоненты используются на условиях своих лицензий. Таблица — ключевые компоненты; полный список зависимостей формируется командами из раздела «Отчёт».

## Ключевые компоненты

| Компонент | Где | Лицензия | Обязательства |
| --- | --- | --- | --- |
| Flutter, Dart SDK | `apps/*`, `packages/*` | BSD-3-Clause | Атрибуция в приложении (экран лицензий) |
| Riverpod, go_router, dio, freezed | `apps/*`, `packages/*` | MIT / BSD-3-Clause | Атрибуция в приложении |
| Шрифт Onest | `packages/zeus_ui/fonts` | SIL OFL 1.1 | Статические начертания сделаны из вариативного шрифта (fontTools instancer); `OFL.txt` лежит рядом, шрифт не продавать отдельно |
| 2GIS Mobile SDK (`dgis_mobile_sdk`) | `apps/mobile` | Коммерческая лицензия 2ГИС | Ключ и договор с 2ГИС на имя заказчика; условия 2ГИС |
| Firebase Cloud Messaging SDK | `apps/mobile` | Apache-2.0 + условия Google | Атрибуция; условия Firebase |
| NestJS, BullMQ, pino, zod | `backend/*` | MIT | Сохранять copyright-уведомления |
| Prisma | `backend/api` | Apache-2.0 | Сохранять NOTICE |
| PostgreSQL | инфраструктура | PostgreSQL License | — |
| Redis | инфраструктура | 7.2 (зафиксирован): BSD-3-Clause · 7.4+: RSALv2 / SSPLv1 · 8.x: + AGPLv3 | Образ закреплён на `redis:7.2`. Переход на 7.4+ — только через ADR; альтернатива без ограничений — Valkey (BSD-3-Clause, совместим по протоколу) |
| CitrineOS (вариант CSMS) | `backend/csms` | Apache-2.0 | Сохранять LICENSE и NOTICE, помечать изменённые файлы |
| SteVe (вариант CSMS) | `backend/csms` | GPL-3.0 | См. ниже |
| MediaMTX | инфраструктура | MIT | — |
| Caddy | инфраструктура | Apache-2.0 | — |
| Prometheus | инфраструктура | Apache-2.0 | — |
| Grafana, Loki | инфраструктура | AGPL-3.0 | Используются без изменений как отдельные сервисы; при изменении кода — раскрыть изменения пользователям сервиса |
| OpenAPI Generator | генерация `packages/zeus_api` | Apache-2.0 | Сгенерированный код лицензией генератора не ограничен |
| Spectral, markdownlint, lychee | CI | Apache-2.0 / MIT | — |

## Правила

- **Новая зависимость** — проверить лицензию до merge. Разрешены без согласования: MIT, BSD-2/3-Clause, Apache-2.0, ISC, Zlib, PostgreSQL, MPL-2.0 (без изменения файлов библиотеки). Требуют решения в PR (и ADR, если компонент ключевой): GPL, LGPL, AGPL, SSPL, RSAL, BUSL, коммерческие.
- **GPL-3.0 (SteVe, если выбран по ADR-0005).** CSMS — отдельный процесс, связь с API только через Redis Streams (ADR-0012), поэтому проприетарный код производной работой не становится. Не копировать код SteVe в `backend/api`, `backend/workers`, `backend/libs`. Изменения в SteVe держать в `backend/csms` под GPL-3.0 с его LICENSE; исходники передаются заказчику вместе с репозиторием.
- **Мобильное приложение и веб-админка** обязаны показывать лицензии open-source: пункт «Лицензии» в профиле → `showLicensePage()` (Flutter собирает их из пакетов автоматически). Лицензии, которых нет в pub-пакетах (2ГИС, шрифты), — регистрировать через `LicenseRegistry.addLicense`.
- **Шрифты и иконки** из макета — проверить лицензию до релиза (Google Fonts — OFL-1.1, допускается встраивание).

## Отчёт

```bash
# npm (production-зависимости бэкенда)
npx license-checker-rseidelsohn --production --summary --start backend/api

# Dart/Flutter
cd apps/mobile && dart pub deps --style=list
# полный текст лицензий — экран «Лицензии» в приложении
```
