# Runbook: сверка платежей

Алерты: `LedgerImbalance` (сумма проводок ≠ 0), `PaymentsMismatch` (сверка нашла расхождение), `FiscalQueueBacklog` и `FiscalReceiptStuck` (чеки). Что проверяется — [wallet-payments «Сверка»](../specs/wallet-payments.md#сверка-b-сделано-2026-12-26).

## Отчёт за день

```bash
pnpm --filter api run ledger:reconcile -- --date=YYYY-MM-DD          # локально; без --date — вчера по Алматы
docker compose exec api node dist/payments/reconcile.cli.js --date=YYYY-MM-DD   # сервер
```

Сначала доводит зависшие пополнения, потом печатает строки `вид  ссылка  сумма  время`. Код выхода 2 — расхождения есть. Персональных данных в выводе нет: только id и суммы.

## `unbalanced` / `LedgerImbalance`

1. Остановить ручные возвраты и выплаты партнёрам.
2. Найти транзакцию в отчёте (ссылка — её `idempotency_key`).
3. Исправление — только компенсирующей транзакцией через `LedgerService.post`. Готового скрипта нет: проводку пишет B разовым скриптом по образцу `ledger/grant.cli.ts`, с записью в аудит. Никогда не править `ledger_entries` напрямую.

## `topup_pending` — пополнение не завершено

Сверка уже спросила эквайера и не получила исхода, или клиента больше нет.

1. `SELECT id, user_id, amount, provider_ref, created_at FROM topups WHERE id = '<ссылка>';`
2. `user_id` пуст — клиент удалён, деньги списаны: возврат на карту через кабинет эквайера, затем вручную `UPDATE topups SET status = 'failed', failure_code = 'user_deleted' WHERE id = …` (проводки нет, баланс не меняется).
3. Иначе — проверить платёж в кабинете эквайера по `provider_ref`. Следующий обход (раз в 5 мин) доведёт пополнение сам, если эквайер ответит.

## `topup_unposted`, `kaspi_unposted` — деньги пришли, баланс не пополнен

Не должно случаться: строка и проводка пишутся в одной транзакции. Если случилось:

1. Сверить сумму с кабинетом эквайера или выпиской Kaspi.
2. Провести недостающую проводку с тем же ключом (`acq:<id>`, `kaspi:<txn_id>`), так же разовым скриптом B: ключ не даст провести дважды.
3. Разобраться, как строка появилась без проводки (баг), прежде чем закрывать алерт.

## Чеки

Чек выдаёт обход оплаченных сессий ([ADR-0019](../adr/0019-fiscal-receipts.md)); очереди нет, всё видно в `charging_sessions`.

1. Какие без чека и почему:
   `SELECT id, cost, settled_at, receipt_attempts, receipt_error FROM charging_sessions WHERE settled_at IS NOT NULL AND cost > 0 AND receipt_url IS NULL ORDER BY settled_at;`
2. `FiscalQueueBacklog` — провайдер не отвечает: смотреть `receipt_error` и логи API (`receipt for session … failed`). Если провайдер недоступен > 1 ч — уведомить бухгалтерию заказчика.
3. `FiscalReceiptStuck` — 20 попыток исчерпаны. Устранив причину, вернуть сессии в обход:
   `UPDATE charging_sessions SET receipt_attempts = 0, receipt_tried_at = NULL WHERE receipt_url IS NULL AND receipt_attempts >= 20;`
   Деньги при этом не двигаются: колонки чека не входят в ledger.
