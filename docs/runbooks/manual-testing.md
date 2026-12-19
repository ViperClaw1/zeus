# Ручная проверка бэка: вход → оплата → зарядка → обрывы

Локально, Git Bash, API на `localhost:3000`. Эндпоинт `GET /wallet` пока не реализован: тестовые деньги — CLI `ledger:grant`, баланс — запросом в БД. Таймаут старта (60 с) и отмену до старта руками не поймать — их покрывают e2e и `pnpm --filter ocpp-sim scenarios`.

## 0. Подготовка (4 терминала)

Нужен `jq` (Windows: `winget install jqlang.jq`, затем новый терминал).

```bash
docker compose -f infra/compose/dev.yml --profile csms up -d
pnpm --filter api prisma migrate deploy && pnpm --filter api prisma db seed   # станция «Манаса» = SIM-1, 120 ₸/кВт·ч
pnpm --filter api start:dev        # терминал A
pnpm --filter csms start           # терминал B
cd tools/ocpp-sim && node src/main.ts --url ws://localhost:8180/steve/websocket/CentralSystemService --id SIM-1 --quiet   # терминал C
```

В dev SteVe регистрирует неизвестные станции сам (`AUTO_REGISTER_UNKNOWN_STATIONS`).

## 1. Вход (OTP_TEST_MODE=true → код `000000`)

Функции и переменные (`CONN`, `S`, `charge`, `bal`) живут только в своём терминале Git Bash; токены общие (ниже). В каждом новом терминале (функции из [manual-testing.sh](manual-testing.sh)):

```bash
source docs/runbooks/manual-testing.sh
otp; login verify "{\"phone\":\"$PHONE\",\"code\":\"000000\"}"; conn
```

429 на `/auth/otp` (60 с между SMS, 5 в час) — в dev `otpreset`, затем `otp` снова.

### Токен истёк (401 `unauthorized`)

Access-токен живёт 15 мин, refresh — 30 дней, но одноразовый: каждый `refresh` выдаёт новую пару.

```bash
refresh                 # в любом окне; новый OTP не нужен
```

- `login` и `refresh` пишут токены в `/tmp/zeus-manual-tokens`; `charge`, `conn`, `watch` перечитывают его сами — новый токен виден во всех окнах, копировать не нужно. В окне без этих функций — `tok`.
- Ответ `refresh_invalid` — refresh-токен истёк или уже использован (повтор отзывает всю цепочку): `otpreset; otp; login verify "{\"phone\":\"$PHONE\",\"code\":\"000000\"}"`.
- Открытый `watch` после истечения токена не рвётся: токен проверяется только при подключении.

Проверить: неверный код → 401 `otp_invalid`; повтор `/auth/otp` раньше 60 с → 429 `otp_resend_too_early`; `"mode":"partner"` → 403 `role_mismatch`.

## 2. Станция и коннектор

```bash
STATION=$(curl -s $API/stations -H "authorization: Bearer $TOKEN" | jq -r '.[] | select(.name=="Манаса") | .id')
echo $STATION   # UUID; пусто — проверьте `curl -s $API/stations -H "authorization: Bearer $TOKEN" | jq '.[].name'`
curl -s $API/stations/$STATION -H "authorization: Bearer $TOKEN" | jq .connectors
CONN=$(curl -s $API/stations/$STATION -H "authorization: Bearer $TOKEN" | jq -r '.connectors[] | select(.type=="CCS2") | .id')
echo $CONN   # UUID; пусто — не задан $STATION
```

Для `POST /sessions` нужен UUID коннектора (`id`), не `ocppConnectorId`.

Статусы в реальном времени: `watch stations` (сам отправляет `{"type":"auth","token":…}`, ответ `{"type":"ready"}`; `wscat` в mintty не работает без TTY).

## 3. Нехватка средств → 402

```bash
uuid() { node.exe -p 'crypto.randomUUID()'; }   # .exe: в Git Bash `node` идёт через winpty и не работает в $(...)
# charge [Idempotency-Key — UUID; по умолчанию новый]
charge() { curl -s -XPOST $API/sessions -H "authorization: Bearer $TOKEN" -H 'content-type: application/json' \
  -H "idempotency-key: ${1:-$(uuid)}" -d "{\"connectorId\":\"$CONN\"}"; echo; }
charge   # 402 insufficient_funds
```

Валидация: ключ не UUID (`charge k1`) → 400.

## 4. Тестовый баланс

```bash
pnpm --filter api build && pnpm --filter api ledger:grant $PHONE 1000   # номер должен один раз войти (шаг 1)
```

Баланс (dev-БД; Prisma Studio сырой SQL не выполняет):

```bash
bal() { docker compose -f infra/compose/dev.yml exec -T postgres psql -U zeus zeus -c \
  "SELECT account, sum(amount)/100 AS tenge FROM ledger_entries
   WHERE account LIKE '%' || (SELECT id FROM users WHERE phone='$PHONE' AND role='client') GROUP BY account"; }
bal   # user_wallet:<id> | 1000
```

## 5. Зарядка и ручная остановка

```bash
K=$(uuid)
S=$(charge $K | tee /dev/stderr | jq -r .id)   # 201, authorized
charge $K   # тот же id; без ключа — 409 session_active
watch sessions/$S   # в отдельном окне: source + login, затем S=<id>; Ctrl+C — выход
```

В WS: `charging`, затем каждые 10 с растут `energyWh`/`cost` (160 кВт ≈ 444 Вт·ч ≈ 53 ₸ за показание).

```bash
curl -s -XPOST $API/sessions/$S/stop -H "authorization: Bearer $TOKEN" -w '%{http_code}\n'   # 202
```

Ожидаемо: `stopping` → `completed`; `user_wallet` уменьшился ровно на `cost`; повторный stop → 409 `session_finished`.

Доступ: WS с токеном другого номера → закрытие 4403; `GET /sessions/$S` от другого номера → 404; WS без auth → 4401 через 5 с.

## 6. Автостоп при 100% батареи

Станция передаёт `socPercent` = 100 → `stopping` со `stopReason: battery_full` → `completed`.

## 7. Автостоп при 100 ₸ на балансе

На кошельке 400 ₸ → `charge` → примерно через минуту `stopping` со `stopReason: low_balance`; после списания остаётся около 100 ₸. Пополнить во время зарядки (раздел 4) — зарядка продлится.

## 8. Короткий разрыв связи

```bash
# терминал C: Ctrl+C, затем
cd tools/ocpp-sim && node src/main.ts --url ws://localhost:8180/steve/websocket/CentralSystemService --id SIM-1 --quiet --drop-after 20 --drop-for 30
# рабочее окно:
charge
```

Ожидаемо: станция `offline` → `online` в `/ws/stations`; сессия всё время `charging`; после переподключения MeterValues досылаются, `energyWh` догоняет скачком.

## 9. Обрыв дольше 10 минут

Ctrl+C в симуляторе посреди зарядки (или `--drop-for 660`). Через 10 мин + до 10 с: `failed`, `station_offline`. Деньги закрываются один раз: списание `cost` (если > 0), иначе проводок нет. Дальше — [station-offline.md](station-offline.md).

## 10. Станция недоступна на старте

Симулятор выключен → `charge` → 409 `station_offline`. Старт на коннекторе с чужой идущей сессией → 409 `connector_busy`.

## 11. Перезапуски

- Адаптер: остановить посреди зарядки, через 30 с запустить — события не теряются, `energyWh`/`cost` догоняют.
- SteVe: `docker compose -f infra/compose/dev.yml restart steve` — станция переподключается сама, сессия продолжается.

Автоматизировано в `tools/ocpp-sim/scenarios/adapter-restart.spec.ts` и `steve-restart.spec.ts`.
