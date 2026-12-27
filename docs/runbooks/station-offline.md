# Runbook: станция не на связи

Алерт: `StationOffline` (нет Heartbeat > 5 мин).

1. Grafana → дашборд «Stations»: когда пропала, были ли ошибки OCPP.
2. Логи CSMS: `docker compose logs csms --since 30m | grep <chargePointId>`.
3. Были ли активные сессии? Если да — через 10 мин офлайн API сам переведёт их в `failed` с `failure_reason = 'station_offline'`, энергия — по последним MeterValues; если станция потом дошлёт StopTransaction, энергия обновится, а `cost` останется равен списанному; неоплаченная разница — в логе API: `tiyn of energy reported after settlement, not charged`. Станция, вернувшаяся с ещё идущей зарядкой, останавливается сама: в логе `is closed, station … still charges: RemoteStop`; несколько повторов сразу после возврата связи нормальны (станция досылает очередь); идут дольше двух минут — станция не выполняет команду, останавливать на месте. Такие сессии — на ручную проверку: `SELECT id, energy_wh, ended_at FROM charging_sessions WHERE failure_reason = 'station_offline' ORDER BY ended_at DESC;`. Пока лежит сам адаптер (нет `csms:alive`), правило не срабатывает.
4. Связаться с заказчиком/партнёром: питание, связь (4G/Ethernet).
5. После восстановления — проверить BootNotification и статусы коннекторов в админке.

## Интервал Heartbeat

Адаптер считает станцию офлайн, если от неё 2 × интервал Heartbeat + 30 с не было ни Heartbeat, ни StatusNotification, ни MeterValues, даже при открытом сокете. Любое сообщение считается признаком жизни: после перезапуска SteVe станция переподключается и сразу шлёт статусы и показания, а до следующего Heartbeat может пройти целый интервал. Интервал должен быть 60 с; SteVe по умолчанию ставит 4 ч. Строку `settings` создаёт сам SteVe при первом старте, поэтому после развёртывания нового окружения один раз:

- UI SteVe → Settings → Heartbeat interval = 1 (мин), или
- `docker compose exec steve-db mariadb -u<root> -p stevedb -e "UPDATE settings SET heartbeat_interval_in_seconds = 60"`.

Станции получают новый интервал только при следующем BootNotification. Станция, загрузившаяся со старым интервалом (4 ч), после снижения настройки будет показана офлайн, пока не перезагрузится: отправить ей Reset (Soft) из UI SteVe.

## Сессия `station_reset`

Станция сообщила разъём свободным без `StopTransaction` (перезагрузка, питание) — через 60 с API переводит сессию в `failed` с `failure_reason = 'station_reset'`, энергия и списание — по последним MeterValues. Проверка та же, что для `station_offline`: `SELECT id, energy_wh, cost, ended_at FROM charging_sessions WHERE failure_reason = 'station_reset' ORDER BY ended_at DESC;` и сверка с журналом станции. Транзакция в SteVe может остаться открытой — на деньги это не влияет.
