# Спецификации

Шаблон — [0000-template.md](0000-template.md). Спека переходит в `Ready`, когда согласованы критерии приёмки и API в [`api/openapi.yaml`](api/openapi.yaml).

| Спека | Фаза | F, ч | B, ч | Статус |
| --- | --- | --- | --- | --- |
| [Вход и роли](auth.md) | 0 | 22 | 36 | Ready |
| [Карта и станция](stations-map.md) | 1 | 66 | 40 + CSMS | Ready |
| [Зарядка](charging-session.md) | 2 | 62 | 80 + 28 | Ready |
| [Кошелёк и платежи](wallet-payments.md) | 2 | 28 | 90 | Ready |
| [Режим партнёра](partner-mode.md) | 3 | 72 | 30 | Ready |
| [Веб-админка](admin-panel.md) | 1–4 | 112 | 48 | Ready |
| [СБ-камеры](cameras.md) | 4 | 30 | 50 | Draft |
| [LED-экраны](led-screens.md) | 4 | 24 | 48 | Draft |
| [Поддержка](support-chat.md) | 5 | 32 | 20 | Ready |
| [Уведомления](notifications.md) | 2, 5 | 14 | 10 | Ready |
| [Нет интернета и ошибки](offline-errors.md) | 2 | в «Уведомлениях» | — | Done |

Не покрыто отдельной спекой (инфраструктура и общее): F — монорепо и UI-кит 34, профиль и история 24, тесты и публикация 28; B — серверы 40, тесты и пилот 40.
