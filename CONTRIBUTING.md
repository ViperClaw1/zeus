# Как работаем

## Ветки и PR

- `main` — всегда деплоится на staging. Прямые пуши запрещены.
- Ветки: `feat/<area>-<short>`, `fix/...`, `chore/...`, `docs/...`. Area: `mobile`, `admin`, `api`, `csms`, `infra`, `docs`.
- Коммиты и заголовки PR — Conventional Commits: `feat(api): partner payouts`. Проверяется в CI — список проверок в [docs/ci.md](docs/ci.md).
- PR ≤ ~400 строк изменений (без сгенерированного кода). Ревью второго разработчика обязательно.
- Изменения в `backend/api/src/{wallet,payments,fiscal}` и `docs/specs/api/openapi.yaml` — ревью обоими (CODEOWNERS).

## Definition of Done

Код + тесты зелёные · спека и OpenAPI обновлены · ADR, если решение архитектурное · задеплоено на staging · проверено на демо-данных.

## Локальный запуск

```bash
# backend
corepack enable && pnpm install
docker compose -f infra/compose/dev.yml up -d   # postgres, redis, csms, mediamtx, ocpp-sim
pnpm --filter api prisma migrate dev && pnpm --filter api start:dev

# flutter
dart pub global activate melos && melos bootstrap
melos run gen            # build_runner + openapi client
cd apps/mobile && flutter run --flavor dev -t lib/main_dev.dart
```

## Качество кода

- Перед PR — `tools/verify/verify.sh` (в Claude Code и Cursor — `/verify`): формат, линт, типы, лимиты размера, границы импортов, knip, контракт, канарейки.
- Лимиты: экран/виджет 250 строк, `build()` 80, контроллер 200, остальной код 400, функция TS 60. Исключение — только в `tools/verify/limits.yaml` с `reason` и ссылкой на задачу, с апрувом ревьюера.
- Канарейки (`tools/verify/canaries.sh`) подбрасывают заведомые нарушения и проверяют, что каждый чекер их ловит. Упала канарейка — сломан конфиг проверки, а не код.

## Лицензии и авторские права

- Код проприетарный ([LICENSE](LICENSE)). Copyright-заголовки в каждом файле не нужны — действует `LICENSE` в корне.
- Каждый `pubspec.yaml` — `publish_to: none`, каждый `package.json` — `"private": true`: случайная публикация в pub.dev/npm невозможна.
- Новая зависимость — проверить лицензию по правилам [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md); GPL/AGPL/SSPL/коммерческие — только с решением в PR.
- Не копировать код из сторонних проектов без совместимой лицензии и указания источника.
