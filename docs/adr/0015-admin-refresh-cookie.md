# ADR-0015: Refresh-токен админки в httpOnly cookie

- **Статус:** Accepted
- **Дата:** 2026-12-13
- **Авторы:** F (решение), B (реализация)
- **Связано:** [спека auth](../specs/auth.md), [спека admin-panel](../specs/admin-panel.md), ADR-0002, ADR-0008

## Контекст

Админка — Flutter Web (ADR-0002). Мобильное приложение хранит refresh-токен в Keychain/Keystore (`flutter_secure_storage`). В браузере такого хранилища нет: всё, что видит JS, можно украсть при XSS. Refresh живёт 30 дней и даёт права роли `admin`: станции, команды станциям, возвраты. В ADR и спеках нет решения, где админка держит токен.

Ограничения:

- В проде админка и API на одном домене: `https://$DOMAIN/` и `https://$DOMAIN/api/*` (Caddy, ADR-0008). Cookie для API — first-party, CORS в проде не нужен.
- В dev разные origin: `flutter run -d chrome` на своём порту, API на `localhost:3000`.
- Мобильное приложение и его контракт не меняются.
- Команда из двух человек, часов на это в бюджете нет: решение должно уложиться в один небольшой PR B.

## Решение

Для входа с `mode: admin` refresh-токен передаётся только в httpOnly cookie `zeus_rt`: `HttpOnly; Secure; SameSite=Strict; Path=<AUTH_COOKIE_PATH>; Max-Age=2592000`. В JSON-ответах вместо него `refreshToken: null`. Access-токен остаётся в памяти вкладки (Bearer, 15 мин). `/auth/refresh` и `/auth/logout` без тела берут токен из cookie. Запросы по cookie принимаются только с `Origin` из `CORS_ORIGINS` или собственного origin. Ротация и обнаружение повторного использования (`family_id`) не меняются. Клиент и партнёр, как и раньше, передают токен в теле.

## Рассмотренные варианты

| Вариант | Плюсы | Минусы |
| --- | --- | --- |
| httpOnly cookie (выбран) | JS не видит refresh, XSS не может его вынести; сессия переживает перезагрузку страницы | B 6–8 ч: cookie, проверка Origin, CORS с credentials в dev |
| `flutter_secure_storage` для Web (localStorage + ключ WebCrypto) | Без изменений бэкенда | Скрипт на странице может вызвать расшифровку: от активного XSS не защищает |
| Только в памяти | Нечего красть, нет работы B | После перезагрузки вкладки снова вход по SMS — неудобно операторам, лишние SMS |

## Последствия

- Утечка refresh админки через XSS исключена. Остаётся риск действий от имени админа, пока открыта вкладка с XSS: его закрывают CSP и отсутствие пользовательского HTML в CanvasKit.
- В dev нужен CORS с `credentials: true` и `withCredentials` у dio на Web.
- Несколько вкладок делят одну cookie. Одновременный refresh из двух вкладок сработает как повторное использование и отзовёт всю цепочку. Админка сериализует refresh между вкладками через Web Locks API (`navigator.locks`) — это задача F.
- После перезагрузки страницы админка вызывает `/auth/refresh` без тела: 200 — сессия восстановлена, 401 — экран входа.

### Задача B (6–8 ч, вне бюджета)

1. **Контракт** (`openapi.yaml` → `melos run gen`):
   - `AuthTokens.refreshToken: [string, 'null']`: null для `mode: admin`, токен в `Set-Cookie`.
   - `RefreshRequest` в `/auth/refresh` и `/auth/logout` — тело необязательно; без `refreshToken` берётся cookie.
   - Ошибки: 401 `refresh_invalid` — нет ни тела, ни cookie (как сейчас для плохого токена); 403 `origin_forbidden` — запрос по cookie с чужого `Origin`.
2. **Cookie:**
   - имя `zeus_rt`, `HttpOnly; Secure; SameSite=Strict; Max-Age` = сроку refresh (30 дней);
   - `Path` из env `AUTH_COOKIE_PATH`: браузер видит путь с префиксом прокси — в проде `/api/v1/auth`, в dev `/v1/auth`;
   - `AUTH_COOKIE_SECURE=false` только для dev по http; в production API без `Secure` не стартует;
   - logout отзывает токен и стирает cookie (`Max-Age=0`).
3. **CSRF:**
   - `SameSite=Strict` — основная защита;
   - запросы по cookie: `Origin` должен быть в `CORS_ORIGINS` или совпадать с собственным, иначе 403. Запросы с токеном в теле (мобайл) не проверяются;
   - при непустом `CORS_ORIGINS` — `enableCors({ origin, credentials: true })`.
4. **Логика** (`auth.controller.ts`, `auth.service.ts`):
   - cookie ставится только для `mode: admin`;
   - заголовок `Cookie` разбирается небольшой функцией, без `cookie-parser`;
   - ротация, семейства и лимиты запросов — без изменений.
5. **Тесты:**
   - unit: разбор заголовка `Cookie` (пустой, несколько cookie, значения в кавычках);
   - e2e:
     - verify admin → `Set-Cookie` со всеми атрибутами, `refreshToken: null`;
     - refresh по cookie → новая cookie, старая — 401;
     - повтор старой cookie → отозвана вся цепочка;
     - без тела и без cookie → 401;
     - чужой `Origin` → 403;
     - logout стирает cookie и отзывает токен;
     - вход клиента и партнёра не изменился.
6. **Документы:**
   - `auth.md` — раздел «Админка (Web)»;
   - `architecture.md` — безопасность;
   - новые env в шаблоне env и в `docs/ci.md`;
   - этот ADR → `Accepted` после ревью F.
