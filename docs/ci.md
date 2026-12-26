# CI/CD

Все проверки — GitHub Actions (`.github/workflows/`), iOS-сборки — Codemagic (`codemagic.yaml`, ADR-0013).
Ветка `main` защищена: merge только через PR, обязательные проверки ниже, 1 approve от CODEOWNERS.

## Проверки на PR

> **Версия Flutter закреплена** (`flutter-version` во всех workflow, сейчас 3.41.1 — как у разработчиков). Новый stable может объявить устаревшими используемые API, и `--fatal-infos` уронит анализ без изменений в коде (так было с 3.50: `package:flutter/material.dart` → `material_ui`). Обновлять осознанно: локально `flutter upgrade`, исправить предупреждения, поднять версию во всех workflow одним PR.
>
> **Временно:** `deploy.yml` запускается только вручную (`workflow_dispatch`); `mobile-release.yml` включён (тег `mobile-v*` и вручную, [google-play.md](runbooks/google-play.md)); `flutter.yml`, `backend.yml`, `ocpp-sim.yml` и job `client-up-to-date` в `contract.yml` уже включены; в `security.yml` отключён `codeql`; в Dependabot закомментированы `pub` и `docker`. Исходные триггеры оставлены в комментариях — вернуть, когда появится соответствующий код.

| Workflow | Когда | Что проверяет | Блокирует merge |
|---|---|---|---|
| `pr-checks.yml` | каждый PR | Conventional-заголовок со scope; размер PR (warning > 800 строк без сгенерированного кода) | да (title) |
| `flutter.yml` | `apps/**`, `packages/**` | `dart format`, `dart analyze --fatal-infos`, тесты + coverage, сборка APK (staging) и веб-админки | да |
| `backend.yml` | `backend/**` | lint, typecheck, миграции на чистой БД, drift схемы Prisma (размигрированная БД против `schema.prisma`, без shadow-БД), unit, e2e (Postgres 16 + Redis 7), property-тесты ledger, docker build api/workers/csms | да |
| `contract.yml` | `openapi.yaml`, `zeus_api`, DTO | Spectral (включая правило `zeus-money-is-int64`), oasdiff breaking changes против `main`, сгенерированный Dart-клиент актуален | да |
| `ocpp-sim.yml` | `backend/csms/**`, сессии, станции, `tools/ocpp-sim/**`; nightly 03:00 Алматы | `infra/compose/ci.yml` с `COMPOSE_PROFILES=csms` (SteVe, MariaDB, адаптер `csms`, API) + сценарии `tools/ocpp-sim/scenarios`: Boot, старт/стоп, MeterValues, обрыв связи, перезапуск адаптера и SteVe посреди зарядки (`docker compose stop`/`start` через `CSMS_STOP_CMD`/`CSMS_START_CMD` и `STEVE_STOP_CMD`/`STEVE_START_CMD`; без них сценарии пропускаются, SteVe-сценарий идёт ~2 мин); отчёт JUnit в артефактах. Локально: тот же `docker compose up`, затем `pnpm --filter ocpp-sim run scenarios` | да (на PR) |
| `docs.yml` | `docs/**`, `*.md`, skills, rules | markdownlint, ссылки (lychee, offline), каждый ADR/спека есть в README-индексе, front matter у skills и Cursor rules | да |
| `security.yml` | каждый PR, push в `main`, еженедельно | gitleaks, dependency-review (high+), CodeQL (TS), Trivy (fs, IaC, секреты) | да |

Обязательные checks в branch protection: `Conventional PR title`, `Format · analyze · test`, `Lint · typecheck · unit · e2e`, `Spectral lint`, `Generated Dart client is up to date`, `Charging scenarios on simulated stations`, `Markdown lint`, `Gitleaks`.
Workflows с `paths`-фильтром не запускаются на нерелевантных PR — в branch protection отметить их как required только после первого запуска (иначе GitHub ждёт вечно) либо добавить job-заглушку.

## Доставка

| Workflow | Триггер | Результат |
|---|---|---|
| `deploy.yml` → `staging` | push в `main` | образы в GHCR (тег = short SHA), веб-админка, `prisma migrate deploy`, `docker compose up -d`, smoke `/api/health` |
| `deploy.yml` → `production` | тег `v*` + ручной approve в environment `production` | бэкап БД, затем то же, что staging |
| `mobile-release.yml` | тег `mobile-v*` или вручную | подписанный AAB (prod API) → Google Play (`internal` по умолчанию; вручную — `alpha`, `production` черновиком или только артефакт); карта R8 и нативные символы — внутри AAB ([runbook](runbooks/google-play.md)) |
| Codemagic `ios-release` | тег `mobile-v*` | IPA (prod API) → TestFlight; отправка в App Store вручную ([runbook](runbooks/mobile-release.md)) |
| Codemagic `ios-staging` | вручную | IPA (staging API) → TestFlight, то же приложение `kz.zeus.app` ([runbook](runbooks/ios-testflight.md)) |

## Секреты и переменные

| Где | Имя | Назначение |
|---|---|---|
| GitHub secrets | `DEPLOY_SSH_KEY`, `DEPLOY_HOST` | SSH на VPS (environments `staging`, `production` — разные значения) |
| GitHub secrets | `DGIS_KEY_STAGING`, `DGIS_KEY_PROD` | содержимое файла `dgissdk.key` 2ГИС SDK (привязан к App ID flavor'а); сборка пишет его в `apps/mobile/assets/dgissdk.key`. Файл не в git; локально — демо-ключ для `kz.zeus.app.dev`, кладётся туда же вручную |
| GitHub secrets | `GOOGLE_SERVICES_JSON` | содержимое `google-services.json` из Firebase с приложениями `kz.zeus.app.dev`, `.staging` и `kz.zeus.app`; сборка пишет его в `apps/mobile/android/app/`. Файл не в git; без него сборка проходит, но push в ней нет (релиз без него не собирается) |
| GitHub secrets (environment `mobile-release`) | `ANDROID_KEYSTORE_B64`, `ANDROID_KEY_PROPERTIES`, `PLAY_SERVICE_ACCOUNT_JSON` | ключ загрузки (upload key) и публикация Android; без ключа релизный AAB в CI не собирается ([runbook](runbooks/google-play.md#2-секреты-github)) |
| GitHub vars | `API_BASE_URL_STAGING`, `API_BASE_URL_PROD` | адрес API для веб-админки: `https://staging.zeus-energy.kz/api/v1`, `https://zeus-energy.kz/api/v1` |
| Codemagic | integration `ZEUS ASC API key`, group `zeus_ios` | App Store Connect; `APP_STORE_APPLE_ID` (Apple ID приложения), `DGIS_KEY` (ключ 2ГИС для `kz.zeus.app`), `GOOGLE_SERVICE_INFO_PLIST` (Firebase, push на iOS; без него IPA не собирается); сертификат и профиль — в Code signing identities ([runbook](runbooks/ios-testflight.md)) |
| Сервер | `/srv/zeus/.env` | runtime-секреты бэкенда (шаблон — `.env.example`); там же `GH_REPO` и `DOMAIN` для `compose.yml` и Caddy. На staging обязательно `NODE_ENV=staging`: в образе зашит `production`, а с ним API не стартует при `OTP_TEST_MODE=true` (ADR-0014). Cookie админки: `AUTH_COOKIE_PATH` зашит в `prod.yml`, `AUTH_COOKIE_SECURE=false` в production запрещён (ADR-0015) |
| Сервер | `docker login ghcr.io` (PAT `read:packages`) | один раз — иначе `docker compose pull` из приватного GHCR упадёт |

Обновления зависимостей — Dependabot (`.github/dependabot.yml`): actions, npm, pub, docker. Заголовки его PR — `chore(deps): …` / `ci(deps): …`, чтобы проходить проверку Conventional PR title.

## Локально перед push

```bash
melos run format:check && melos run analyze && melos run test
pnpm -r lint && pnpm -r typecheck && pnpm -r test
npx @stoplight/spectral-cli lint docs/specs/api/openapi.yaml
npx markdownlint-cli2 "docs/**/*.md" "*.md"
```
