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
