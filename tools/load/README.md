# Нагрузочный тест (k6, базовый)

Скрипт `k6.js` (план, Н14). Одновременно идут три сценария:

| Сценарий | Что делает | По умолчанию |
| --- | --- | --- |
| `rest` | `GET /stations` и `GET /wallet` с постоянной частотой | 50 запр./с, 5 мин |
| `realtime` | клиенты на `/v1/ws/stations`: `auth`, затем слушают события | 200 соединений |
| `charging` | старт → `charging` → 60 с зарядки → стоп → `completed` на станциях `tools/ocpp-sim` | 10 параллельно |

Цели (thresholds): p95 REST < 300 мс, ошибок REST < 1 %, проверок > 99 %, все зарядки завершились. Если цель не достигнута, k6 выходит с ненулевым кодом.

Запускается вручную против staging (`OTP_TEST_MODE=true`). Против prod не запускать: вход по тестовому коду там запрещён.

## Подготовка (один раз)

1. **Пользователи.** Номера — `PHONE_PREFIX` + 4 цифры: `+77008800000` … `+77008800019`. Аккаунт создаётся при первом входе, поэтому сначала короткий прогон без зарядок:

   ```bash
   docker run --rm -i -e BASE=https://staging.zeus-energy.kz/api -e CHARGERS=0 -e DURATION=30s grafana/k6 run - < tools/load/k6.js
   ```

2. **Деньги** первым 10 номерам (**сервер**, `/srv/zeus`, с `export TAG=…`):

   ```bash
   for i in $(seq 0 9); do docker compose -f compose.yml exec -T api node dist/ledger/grant.cli.js +7700880000$i 5000; done
   ```

   60 с на 60 кВт × 120 ₸/кВт·ч ≈ 120 ₸, так что 5000 ₸ хватит на много прогонов.

3. **Станции** `LOAD-1` … `LOAD-10`. Каждую добавить в SteVe (Charge Points → Add, chargeBoxId `LOAD-n`; [staging-setup](../../docs/runbooks/staging-setup.md), раздел 7). Затем создать в нашей БД (**сервер**):

   ```bash
   docker compose -f compose.yml exec -T postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB"' <<'SQL'
   INSERT INTO stations (id, number, name, address, lat, lon, ocpp_id, price_per_kwh)
   SELECT gen_random_uuid(), 900 + n, 'LOAD-' || n, 'нагрузочный тест', 43.23, 76.90, 'LOAD-' || n, 12000
   FROM generate_series(1, 10) n ON CONFLICT DO NOTHING;
   INSERT INTO connectors (id, station_id, ocpp_connector_id, type, current_type, power_kw)
   SELECT gen_random_uuid(), id, 1, 'CCS2', 'DC', 60 FROM stations WHERE name LIKE 'LOAD-%'
   ON CONFLICT DO NOTHING;
   SQL
   ```

   Станции видны клиентам staging на карте. После теста их можно выключить в админке.

## Запуск

1. **ПК**, Git Bash — 10 симуляторов (окно держать открытым):

   ```bash
   cd /d/zeus/tools/ocpp-sim
   for n in $(seq 1 10); do
     node src/main.ts --url wss://staging.zeus-energy.kz/steve/websocket/CentralSystemService \
       --id LOAD-$n --connectors 1 --power 60 --meter-interval 10 --quiet &
   done
   ```

   Проверить, что все онлайн: `curl -s $API/stations -H "authorization: Bearer $TOKEN" | jq '[.[] | select(.name|startswith("LOAD-")) | .online]'`.
2. **ПК**, второе окно:

   ```bash
   cd /d/zeus
   docker run --rm -i -e BASE=https://staging.zeus-energy.kz/api grafana/k6 run - < tools/load/k6.js | tee load-$(date +%F).txt
   ```

   Сначала `setup` входит 20 номерами, это ~45 с: на `/auth` лимит 30 запросов в минуту с одного IP. Повторный запуск раньше чем через минуту не ломается: на 429 `otp_resend_too_early` действует прежний код. `DURATION` не больше 14 мин, потому что access-токен живёт 15 мин.
3. Остановить симуляторы: `kill %1 %2 …` или закрыть окно.

Параметры через `-e`: `BASE`, `USERS` (20), `CHARGERS` (10, не больше числа станций `LOAD-n`), `RPS` (50), `DURATION` (5m), `WS` (200), `PHONE_PREFIX` (`+7700880`).

Во время теста смотреть Grafana staging: память и CPU API, Postgres, ошибки 5xx ([monitoring](../../docs/runbooks/monitoring.md)).

## Результаты

| Дата | Где | Параметры | p95 REST | Ошибки REST | WS | Зарядки | Вывод |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-26 | локально, проверка скрипта | `USERS=3 CHARGERS=0 RPS=20 WS=20 DURATION=40s` | 191 мс | 0 % | 20/20 | — | скрипт рабочий; сценарий зарядки не проверен: SteVe на dev-стенде был перегружен |

Если p95 выше цели, сначала проверить места, отмеченные `ponytail:`: индексы в `stats.repository.ts` и `admin-audit.repository.ts`, ожидание команд внутри процесса API.
