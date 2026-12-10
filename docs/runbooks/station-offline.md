# Runbook: станция не на связи

Алерт: `StationOffline` (нет Heartbeat > 5 мин).

1. Grafana → дашборд «Stations»: когда пропала, были ли ошибки OCPP.
2. Логи CSMS: `docker compose logs csms --since 30m | grep <chargePointId>`.
3. Были ли активные сессии? Если да — через 10 мин офлайн API сам переведёт их в `failed` с `failure_reason = 'station_offline'`, энергия — по последним MeterValues; если станция потом дошлёт StopTransaction, энергия обновится. Такие сессии — на ручную проверку: `SELECT id, energy_wh, ended_at FROM charging_sessions WHERE failure_reason = 'station_offline' ORDER BY ended_at DESC;`. Пока лежит сам адаптер (нет `csms:alive`), правило не срабатывает.
4. Связаться с заказчиком/партнёром: питание, связь (4G/Ethernet).
5. После восстановления — проверить BootNotification и статусы коннекторов в админке.
