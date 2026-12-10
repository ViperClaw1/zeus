# SPEC: Зарядка

- **Статус:** Ready
- **Владельцы:** F экраны · B API + CSMS
- **Часы:** F 62 ч (QR/лимит/старт 26, живая зарядка 36) · B 80 ч CSMS + 28 ч realtime
- **Фаза / гейт:** 2 / Д52
- **Figma:** Mobile UI «Сканирование QR-кода», «Session charge limit», «Зарядка идёт» ×2, «Зарядка завершена» ×2, «ZEUS — Анимация зарядки»
- **ADR:** 0005, 0007, 0012

## Цель

Клиент запускает зарядку по QR или из карточки станции, видит процесс в реальном времени и получает итог с чеком.

## Конечный автомат сессии

`pending → authorized → charging → stopping → completed | failed`

| Переход | Триггер |
| --- | --- |
| pending → authorized | холд на лимит в ledger успешен |
| authorized → charging | `TransactionStarted` от CSMS |
| authorized → failed | RemoteStart Rejected / таймаут 60 с → снять холд |
| charging → stopping | пользователь «Стоп», достигнут лимит, кабель отключён |
| stopping → completed | `TransactionStopped` → списание по факту, снятие остатка холда, чек, начисление партнёру |
| charging → failed | станция офлайн > 10 мин без StopTransaction → закрытие по последним MeterValues, флаг на ручную проверку |

## Критерии приёмки

- [ ] QR со станции открывает выбор коннектора нужной станции; чужой QR — понятная ошибка.
- [ ] Лимит: сумма (₸) или кВт·ч; холд = лимит × тариф; при нехватке баланса — переход на пополнение.
- [ ] Экран зарядки обновляется ≤ 2 с: мощность, кВт·ч, сумма, SoC (если станция передаёт), время.
- [ ] Свернуть и вернуться — состояние восстанавливается из REST-снимка.
- [ ] Итог: кВт·ч, длительность, сумма, ссылка на фискальный чек.
- [ ] Повторное нажатие «Старт» не создаёт вторую сессию (идемпотентный ключ).

## API

| Метод | Путь | Назначение |
| --- | --- | --- |
| POST | `/sessions` | Старт (connectorId, limit, idempotencyKey) |
| GET | `/sessions/{id}` | Снимок |
| POST | `/sessions/{id}/stop` | Остановка |
| GET | `/sessions?status=&page=` | История |
| WS | `session:{id}` | `session.update` |

## Тесты

- B: сценарии на симуляторе OCPP в CI (`tools/ocpp-sim`): нормальная зарядка, отказ станции, обрыв связи в процессе, лимит достигнут.
- F: unit на notifier сессии (реконнект, восстановление); Patrol — полный сценарий на staging-симуляторе.

## Состояние реализации

**Н5, PR 1 — контракт и данные (B).**

- Таблица `charging_sessions` (миграция `charging_sessions`): статус по автомату выше, лимит — сумма в тиынах **или** кВт·ч (CHECK в БД), `idTag` для RemoteStart, `ocppTransactionId` после `TransactionStarted`, последние показания (`energyWh`, `powerW`, `socPercent`, `lastMeterAt`). Денежные поля (`cost`) — 0 до ledger (Н6).
- Одна активная сессия на коннектор — уникальный `active_connector_id` (= коннектор, пока сессия не `completed`/`failed`, иначе NULL). Повтор «Старт» — уникальный `(user_id, idempotency_key)`.
- Сессия переживает удаление аккаунта (`user_id` → NULL) и не даёт удалить коннектор из админки (409 `connector_in_use`).
- Шина (`backend/libs/ocpp-contracts`): события `TransactionStarted`, `MeterValuesReceived`, `TransactionStopped`; команды `RemoteStartTransaction`, `RemoteStopTransaction` в `ocpp.commands`; ответы `CommandResult` в `ocpp.command-results` (`Accepted`/`Rejected` — станция, `Failed` — SteVe отказал или таймаут 30 с). `TransactionStarted` сопоставляется с сессией по `(stationId, connectorId, idTag)`.
**Н5, PR 2 — команды (B).** Адаптер выполняет `RemoteStartTransaction`/`RemoteStopTransaction` из `ocpp.commands` и пишет ответ в `ocpp.command-results` (см. architecture §2.2). `idTag` — свой на каждую сессию (до 20 символов), адаптер регистрирует его в SteVe сам. Команда старше 60 с не отправляется (`Failed: expired`) — поздний старт после `authorized → failed` недопустим. Сценарии: `tools/ocpp-sim/scenarios/commands.spec.ts` (старт, повтор по тому же тегу, занятый коннектор, стоп, неактивная транзакция, просроченная команда).

**Н5, PR 3a — события транзакции → сессия (B).**

- Адаптер раз в опрос читает из MariaDB SteVe новые (по курсору `transaction_pk`) и все открытые транзакции и последнее показание каждой открытой; публикует `TransactionStarted`, `MeterValuesReceived` (только более свежее, чем уже отправленное), `TransactionStopped`. Состояние — в Redis рядом со снимком статусов, в одной транзакции с событиями. Обрыв связи: станция досылает очередь после реконнекта, SteVe её сохраняет, адаптер подхватывает следующим опросом — восстановление без отдельной логики.
- API (`backend/api/src/sessions`): `authorized → charging` по `(станция, коннектор, idTag)`; показания — `energyWh` = регистр − `meterStartWh`, `powerW`, `socPercent`, более старое показание игнорируется; `charging | stopping → completed` с энергией по `meterStopWh`, коннектор освобождается. Каждый переход — один условный `UPDATE`: повтор или опоздавшее событие ничего не меняет.
- Транзакция без сессии (запуск со станции, чужой тег) — предупреждение в логе.
**Н5, PR 3b — REST и команды (B).**

- `POST /sessions` (роль `client`, обязателен `Idempotency-Key`): станция на связи, коннектор `available` или `occupied` (кабель уже вставлен — Preparing) → сессия `authorized`, коннектор занят ею, в `ocpp.commands` уходит RemoteStart с `idTag` сессии. Повтор с тем же ключом — та же сессия, команда не дублируется. Холда пока нет: `pending` и 402 появятся с ledger (Н6).
- `GET /sessions` (свои, новые сверху, по 20, курсор = id последней), `GET /sessions/{id}` (чужая — 404), `POST /sessions/{id}/stop` (202): `charging → stopping` + RemoteStop; до старта — `failed` / `cancelled`; во время `stopping` — снова 202; после завершения — 409 `session_finished`.
- `ocpp.command-results` (группа `api`): RemoteStart `Rejected` → `failed` / `station_rejected`, `Failed` → `station_unreachable`; RemoteStop не прошёл → обратно `charging`, клиент может повторить.
- Таймаут старта: раз в 10 с сессии в `pending`/`authorized` старше 60 с → `failed` / `start_timeout`. Таймер в процессе API (несколько реплик безопасны — условный `UPDATE`); в BullMQ — когда появится `backend/workers`.
- Станция стартовала после того, как сессия стала `failed` (поздний старт, отмена): транзакция привязывается к этой сессии и сразу останавливается RemoteStop; энергия записывается, статус остаётся `failed` — на ручную проверку.
- Коды ошибок: `validation_failed` (400), `not_found` (404), `connector_busy`, `connector_unavailable`, `station_offline`, `session_finished` (409).

**Н5 — правило 10 минут (B).** У станции `offline_since` — момент перехода в офлайн (сбрасывается при подключении). Тот же таймер раз в 10 с переводит `charging`/`stopping` на станции, офлайн дольше 10 мин, в `failed` / `station_offline`: итог — по последним MeterValues, коннектор свободен, сессия на ручную проверку ([runbook](../runbooks/station-offline.md)). Пока нет `csms:alive` (лежит адаптер), правило не срабатывает: флаги станций устарели. Если `StopTransaction` придёт позже, итоговая энергия запишется, статус останется `failed`.

**Не сделано в Н5:** WS `session:{id}` (Н6), деньги — холд, списание, чек (Н6–Н7).
