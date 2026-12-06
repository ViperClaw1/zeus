# Runbook: станция не на связи

Алерт: `StationOffline` (нет Heartbeat > 5 мин).

1. Grafana → дашборд «Stations»: когда пропала, были ли ошибки OCPP.
2. Логи CSMS: `docker compose logs csms --since 30m | grep <chargePointId>`.
3. Были ли активные сессии? Если да — сессия перейдёт в `failed` через 10 мин с расчётом по последним MeterValues; пометить на ручную проверку.
4. Связаться с заказчиком/партнёром: питание, связь (4G/Ethernet).
5. После восстановления — проверить BootNotification и статусы коннекторов в админке.
