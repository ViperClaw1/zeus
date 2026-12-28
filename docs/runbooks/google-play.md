# Runbook: первый релиз в Google Play

Android-сборку делает GitHub Actions: [`mobile-release.yml`](../../.github/workflows/mobile-release.yml) собирает подписанный AAB (`prod`, API `zeus-energy.kz`) и загружает его в Google Play.
Шаги 1–8 делаются один раз, дальше каждая версия — это тег `mobile-vX.Y.Z` ([mobile-release.md](mobile-release.md)).

| Запуск `mobile-release.yml` | Куда |
| --- | --- |
| тег `mobile-v*` | Google Play → Internal testing, сразу доступно тестировщикам |
| вручную, `track: internal` | то же |
| вручную, `track: alpha` | Closed testing, черновик релиза — выкатить в Play Console |
| вручную, `track: production` | Production, черновик релиза — выкатить в Play Console |
| вручную, `upload` выключен | только AAB в артефактах, без загрузки (шаг 5) |
| вручную, `api: staging` | то же приложение `kz.zeus.app`, но с API `staging.zeus-energy.kz` — для тестировщиков, пока нет prod; в `production` такую сборку workflow не пустит |

Пока prod-бэкенд не поднят, сборка с `api: prod` в тесте показывает «Нет подключения к интернету»: `zeus-energy.kz` на 2026-12-24 указывает на хостинг сайта (Plesk, самоподписанный сертификат), а не на наш сервер. Для тестирования собирайте с `api: staging`. Тег `mobile-v*` всегда собирает prod.

Флейворы на Android — отдельные приложения: `kz.zeus.app` (prod), `kz.zeus.app.staging`, `kz.zeus.app.dev`. В Google Play публикуется только `kz.zeus.app`; staging для проверок — APK из `flutter.yml`.

## Что нужно заранее

- Аккаунт разработчика Google Play заказчика ($25 один раз) и проверка личности владельца — 1–3 дня.
- Тип аккаунта решает, когда можно выйти в production:
  - **Organization** (на юрлицо): нужен D-U-N-S, тот же, что для Apple. Production доступен сразу.
  - **Personal** (на физлицо): перед production нужно закрытое тестирование — **не меньше 12 тестировщиков 14 дней подряд**, потом заявка на доступ к production и проверка Google (до 7 дней). Это ~3 недели: с крайним сроком подачи Д90 закрытое тестирование надо начать **не позже Д70**.
- Файл ключа 2ГИС для `kz.zeus.app` (секрет `DGIS_KEY_PROD`) и `google-services.json` с приложением `kz.zeus.app` (секрет `GOOGLE_SERVICES_JSON`; в текущем файле оно уже есть).
- Политика конфиденциальности и страница «удалить аккаунт» (Google требует веб-ссылку в дополнение к удалению в приложении): `https://zeus-energy.kz/privacy-policy` и `https://zeus-energy.kz/delete-account`. Это статичные страницы из `infra/site/`, их отдаёт Caddy на нашем сервере отдельно от админки; на staging — те же пути. Новый текст от заказчика — правка HTML в `infra/site/` и деплой.
- **От заказчика (З):** контакты поддержки (e-mail обязательно), тексты и скриншоты RU/KK, иконка 512×512.

## 1. Ключ загрузки (upload key)

Google Play подписывает приложение своим ключом (Play App Signing, обязательно для новых приложений). Мы подписываем AAB только **ключом загрузки**: его можно сбросить через поддержку Google, если он потерян. Создаётся один раз, на любом компьютере с JDK 17:

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload \
  -dname "CN=ZEUS, O=ZEUS, C=KZ"
```

- Пароль один и тот же для хранилища и ключа (в PKCS12 по-другому нельзя).
- `upload-keystore.jks` и пароль — в менеджер паролей заказчика и команды. Не в git (`*.jks` в `.gitignore`), не в чаты и не в задачи.

## 2. Секреты GitHub

### 2.1. Environment

GitHub → репозиторий → Settings → Environments → **New environment** → имя `mobile-release` (символ в символ: на него ссылается workflow) → Configure environment. В Deployment branches and tags: Selected branches and tags → Add rule: ветка `main`, тег `mobile-v*`.

Секреты ниже добавляются **в этот environment**: Environment secrets → Add environment secret. Секрет на уровне репозитория (Settings → Secrets and variables → Actions) тоже работает, но environment надёжнее: секреты подписи видит только релизный workflow.

Что куда:

| Секрет | Откуда | Что вставить |
| --- | --- | --- |
| `ANDROID_KEYSTORE_B64` | `upload-keystore.jks` из шага 1 | файл в base64, одной строкой (2.2) |
| `ANDROID_KEY_PROPERTIES` | пароль и alias из шага 1 | четыре строки (2.3) |
| `PLAY_SERVICE_ACCOUNT_JSON` | JSON-ключ из шага 6 | весь JSON-файл как есть, от `{` до `}`; до шага 6 можно не задавать |
| `DGIS_KEY_PROD`, `GOOGLE_SERVICES_JSON` | уже есть на уровне репозитория | ничего не делать ([ci.md](../ci.md#секреты-и-переменные)) |

### 2.2. `ANDROID_KEYSTORE_B64`

Надёжнее всего не копировать base64 из терминала (перенос строки или пробел при вставке ломают значение — `base64: error: invalid input`), а записать в файл и залить через `gh`:

```bash
# Git Bash, в папке с upload-keystore.jks
base64 -w0 upload-keystore.jks > keystore.b64
gh secret set ANDROID_KEYSTORE_B64 --env mobile-release < keystore.b64
rm keystore.b64
```

Без `gh`: открыть `keystore.b64` в редакторе, Ctrl+A, Ctrl+C и вставить в поле Value. Это одна длинная строка из `A–Z a–z 0–9 + / =` (для ключа RSA 2048 — около 3–4 тыс. символов), без `-----BEGIN…`, пробелов и кавычек.

PowerShell вместо Git Bash:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\upload-keystore.jks")) | Set-Content -NoNewline keystore.b64
```

`certutil -encode` не годится как есть: он режет строку по 64 символа и добавляет `BEGIN/END`.

Проверка, что значение правильное (должно вывести `upload, …, PrivateKeyEntry`):

```bash
base64 -d keystore.b64 > check.jks && keytool -list -keystore check.jks && rm check.jks
```

### 2.3. `ANDROID_KEY_PROPERTIES`

Ровно четыре строки, без кавычек и пробелов вокруг `=`; пароль — тот, что вводили в `keytool` в шаге 1, в обеих строках одинаковый:

```properties
storeFile=upload-keystore.jks
storePassword=MyS3cretPass
keyAlias=upload
keyPassword=MyS3cretPass
```

- `storeFile` — именно `upload-keystore.jks`, а не путь на вашем компьютере: workflow сам кладёт файл в `apps/mobile/android/app/` под этим именем.
- `keyAlias` — значение `-alias` из шага 1 (`upload`). Если забыли: `keytool -list -keystore upload-keystore.jks` → первое слово в строке `…, PrivateKeyEntry`.
- Через `gh`: сохранить четыре строки в файл `key.properties` и `gh secret set ANDROID_KEY_PROPERTIES --env mobile-release < key.properties`, затем удалить файл.

Шаг Restore keystore в workflow проверяет оба секрета: base64 декодируется, все четыре строки есть, пароль и alias подходят к хранилищу. Ошибка в любом — сборка падает сразу с понятным сообщением. Без этих секретов релизный AAB в CI не соберётся вообще: AAB с debug-подписью Google не примет ([`build.gradle.kts`](../../apps/mobile/android/app/build.gradle.kts)).

## 3. Приложение в Play Console

[play.google.com/console](https://play.google.com/console) → Create app:

- App name: «ZEUS — зарядка электромобилей» (до 30 символов, можно поменять до релиза). Default language: **Russian – ru-RU**.
- App or game: App. Free or paid: **Free** (поменять на paid потом нельзя; оплата зарядки идёт мимо Google Play, это разрешено — товар физический).
- Принять Developer Program Policies и US export laws.

Package name в консоли не вводится: он фиксируется первым загруженным AAB (`kz.zeus.app`) и потом не меняется.

## 4. Первая сборка

1. Изменения из этого runbook (workflow, `build.gradle.kts`) должны быть в `main`, версия — в `apps/mobile/pubspec.yaml`.
2. Actions → **Mobile release (Android)** → Run workflow → ветка `main`, **upload выключен** → Run. Сборка 15–25 минут.
3. Run → Artifacts → `android-release` → скачать архив. В нём `app-prod-release.aab` (~130 МБ, внутри уже лежат карта R8 и нативные символы — Play забирает их сам), `mapping.txt` и `symbols/` (для расшифровки стека Dart при `--obfuscate`: `flutter symbolize`). Архив хранится 90 дней; для релизных версий сохраните его рядом с ключом.

## 5. Первая загрузка — вручную

Google Play API не принимает сборки приложения, в которое ещё ничего не загружали вручную, поэтому первый AAB загружается через консоль.

1. Play Console → приложение → Test and release → Testing → **Internal testing** → Create new release.
2. App integrity: Google предложит **Play App Signing** с ключом, созданным Google, — согласиться (Use Google-generated key).
3. Upload → `app-prod-release.aab`. Release name подставится из версии (`0.1.0 (10042)`). Release notes RU — из `apps/mobile/CHANGELOG.md`.
4. Next → Save and publish.
5. Internal testing → Testers → создать список `Команда` (до 100 e-mail, нужны Google-аккаунты) → скопировать ссылку для участия и разослать. Тестировщик открывает ссылку, принимает приглашение и ставит ZEUS из Google Play.

Внутреннее тестирование не требует ревью Google и заполненной карточки; сборка доступна через несколько минут. После этой выкладки приложение перестаёт быть черновиком, и workflow может загружать сборки сам.

## 6. Сервисный аккаунт для автоматической загрузки

1. [console.cloud.google.com](https://console.cloud.google.com) → проект заказчика (или новый `zeus-play`) → APIs & Services → Library → **Google Play Android Developer API** → Enable.
2. IAM & Admin → Service accounts → Create: имя `github-play-upload`, роли в проекте не нужны. Keys → Add key → JSON → скачать.
3. Play Console → Users and permissions → Invite new users → e-mail сервисного аккаунта (`…@….iam.gserviceaccount.com`) → App permissions → `ZEUS`: **View app information**, **Release to testing tracks**, **Release apps to production…** → Invite.
4. Содержимое JSON → секрет `PLAY_SERVICE_ACCOUNT_JSON` (шаг 2). Файл удалить с диска после сохранения в менеджер паролей.

Права начинают действовать не сразу — до суток. Проверка: Run workflow с `track: internal` и включённым `upload`.

## 7. Содержимое приложения (Policy → App content)

Без этого раздела нельзя выйти ни в закрытое тестирование, ни в production.

| Пункт | Ответ |
| --- | --- |
| Privacy policy | URL от заказчика (З) |
| App access | All or some functionality is restricted → инструкция: вход по номеру телефона, номера и код демо-аккаунтов **клиента** и **партнёра**; партнёр входит тем же экраном, роль решает сервер ([auth](../specs/auth.md)) |
| Ads | No ads |
| Content rating | анкета IARC: категория Utility/Productivity, на все вопросы о насилии и т. п. — нет; в приложении есть чат с поддержкой (обмен сообщениями с оператором) |
| Target audience | 18+ |
| News app | No |
| Data safety | см. ниже |
| Government app | No |
| Financial features | вопрос о финансовых функциях: кошелёк приложения для оплаты зарядки — не банковская и не платёжная услуга; ответ согласовать с заказчиком |
| Account deletion | в приложении — Профиль → удалить аккаунт; плюс веб-ссылка (З) |

**Data safety** (по факту кода; сверить перед отправкой):

| Данные | Собираются | Зачем | Передаются третьим лицам |
| --- | --- | --- | --- |
| Номер телефона | да, обязательно | вход, аккаунт | SMS-шлюз в РК — это обработчик, не «передача» |
| Точное и приблизительное местоположение | да, по желанию | ближайшая станция на карте | нет |
| История покупок / платежей | да | кошелёк, история зарядок | эквайер (обработчик) |
| Фото | да, по желанию | вложения в чат поддержки | нет |
| Сообщения в приложении | да | чат поддержки | нет |
| Идентификаторы устройства | push-токен | push (FCM) | нет |

Шифрование при передаче — да (только HTTPS). Удаление данных по запросу — да. Сбор отчётов о сбоях в мобильном приложении пока нет (Sentry только на бэкенде); если появится — добавить «Диагностику».

## 8. Карточка в Google Play (Grow users → Store presence)

- **Main store listing** RU: название (≤ 30), краткое описание (≤ 80), полное (≤ 4000), иконка 512×512 PNG, feature graphic 1024×500, от 2 до 8 скриншотов телефона (16:9 или 9:16, сторона от 1080 px). Затем **Add translation → Kazakh – kk** с теми же полями.
- **Store settings:** категория Maps & Navigation или Auto & Vehicles, e-mail поддержки, сайт.
- **Countries / regions:** только Kazakhstan.

## 9. Закрытое тестирование и production

1. Testing → **Closed testing** → трек `Alpha` → Testers: список e-mail или Google Group. Для аккаунта Personal — 12+ человек, которые приняли приглашение и не удаляли приложение 14 дней.
2. Релиз в трек: Run workflow с `track: alpha` → в Play Console релиз появится черновиком → Review release → Start rollout. Закрытое тестирование проходит ревью Google (обычно 1–3 дня).
3. Personal: Dashboard → Apply for production (через 14 дней), ответы о тестировании.
4. Production: Run workflow с `track: production` → черновик → Countries: Kazakhstan → Start rollout. Ревью — от нескольких часов до 7 дней. Крайний срок подачи — Д90 ([план](../implementation_plan.md)).

## Если сборка упала

| Шаг | Сообщение | Что делать |
| --- | --- | --- |
| Restore keystore | `add secret ANDROID_KEYSTORE_B64` / `ANDROID_KEY_PROPERTIES` | шаг 2; секреты должны быть в environment `mobile-release` или репозитории |
| Restore keystore | `not valid base64` (`base64: error: invalid input`) | значение испорчено при копировании — залить заново из файла (2.2) |
| Restore keystore | `keystore password or keyAlias … is wrong` | пароль или alias в `ANDROID_KEY_PROPERTIES` не те (2.3) |
| Build AAB | `Keystore was tampered with, or password was incorrect` | неверный пароль в `ANDROID_KEY_PROPERTIES` или испорчен base64 |
| Build AAB | `add secret DGIS_KEY_PROD` / `no pushes without it` | секреты 2ГИС и Firebase ([ci.md](../ci.md#секреты-и-переменные)) |
| Upload | `Package not found: kz.zeus.app` | первая загрузка не сделана вручную (шаг 5) |
| Upload | `The caller does not have permission` | права сервисного аккаунта ещё не применились или не выданы (шаг 6) |
| Upload | `Only releases with status draft may be created on draft app` | приложение ещё черновик: выпустить первую сборку в Internal testing вручную (шаг 5) |
| Upload | `APK specifies a version code that has already been used` | build number = 10000 + номер запуска workflow; перезапуск того же run даёт тот же номер — запустить workflow заново |
| Upload | `uploaded with the wrong key` | AAB подписан не тем upload key, что зарегистрирован в Play App Signing |

## Ограничения первой сборки

- **Иконка** — знак «Z» из логотипа (2026-12-26). Для карточки в Play Console: `apps/mobile/store/google-play-icon-512.png`.
- Карта 2ГИС на релизной сборке работает, только если `DGIS_KEY_PROD` выпущен для `kz.zeus.app`: проверить на телефоне из Internal testing.
