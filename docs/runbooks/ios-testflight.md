# Runbook: первая iOS-сборка в TestFlight

Mac не нужен: сборку и подпись делает Codemagic ([ADR-0013](../adr/0013-ios-builds-codemagic.md)), всё остальное делается в браузере.
Шаги 1–6 делаются один раз, дальше каждая сборка — это шаг 7.

| Workflow в `codemagic.yaml` | Запуск | API | Зачем |
| --- | --- | --- | --- |
| `ios-staging` | вручную | `staging.zeus-energy.kz` | демо и тестирование, пока нет prod |
| `ios-release` | тег `mobile-v*` | `zeus-energy.kz` | релиз ([mobile-release.md](mobile-release.md)) |

Обе сборки уходят в одно приложение `kz.zeus.app` в App Store Connect. Во флейворах на iOS только точка входа (`-t lib/main_<env>.dart`), Xcode-схем `dev | staging | prod` нет. Приложение только для iPhone: поддержку iPad можно добавить позже, а убрать после выхода в App Store нельзя.

## Что нужно заранее

- Членство в Apple Developer Program заказчика ($99 в год). Аккаунт оформлен как **Individual** (на физлицо): D-U-N-S не нужен, продавцом в App Store будет имя владельца, а не компания. Перевести аккаунт на организацию можно позже через поддержку Apple Developer (понадобится D-U-N-S) — решить до подачи в App Store.
- Вход под Apple ID **владельца** (Account Holder). В аккаунте Individual приглашённые участники видят только App Store Connect, раздел Certificates, Identifiers & Profiles им недоступен даже с ролью Admin. Поэтому шаги 1 и 5.2 делает только владелец; остальное может делать и приглашённый Admin.
- Вход под чужим Apple ID требует кода двухфакторной аутентификации с устройства владельца — договоритесь заранее. Пароль и коды владельца не записывайте в репозиторий, задачи и чаты.
- Файл ключа 2ГИС `dgissdk.key`, выпущенный для `kz.zeus.app`. Убедитесь у 2ГИС, что ключ подходит и для iOS (bundle ID), а не только для Android. Из секрета GitHub `DGIS_KEY_PROD` ключ обратно не прочитать, нужен исходный файл.

## 1. App ID (владелец)

Проверьте справа вверху, что выбрана команда владельца (Individual): Apple ID может состоять в нескольких командах.

[developer.apple.com](https://developer.apple.com/account) → Certificates, IDs & Profiles → Identifiers → «+» → App IDs → App:

- Description: `ZEUS`, Bundle ID: **Explicit** `kz.zeus.app`.
- Capabilities пока не включать. Push Notifications включаются вместе с push на iOS (см. «Ограничения»).

## 2. Приложение в App Store Connect

[appstoreconnect.apple.com](https://appstoreconnect.apple.com) → Apps → «+» → New App:

- Platform: iOS. Name — уникальное во всём App Store: `ZEUS`, скорее всего, занято, подойдёт, например, «ZEUS — зарядка электромобилей». До релиза название можно поменять.
- Primary Language: Russian. Bundle ID: `kz.zeus.app`. SKU: `zeus-kz-app`. User Access: Full Access.

После создания: App Information → General Information → **Apple ID** (число вида `67xxxxxxxx`) — это `APP_STORE_APPLE_ID` для шага 6.

## 3. Ключ App Store Connect API

App Store Connect → Users and Access → Integrations → App Store Connect API → Team Keys. В первый раз владелец нажимает Request Access (приглашённому Admin кнопка недоступна). Дальше: «+» → Name `Codemagic`, Access **App Manager** → Generate.

- Скачайте `.p8` сразу: второй раз Apple его не отдаст. Сохраните также **Issuer ID** (над таблицей) и **Key ID**.
- `.p8` — секрет: храните его в менеджере паролей, не в git и не в чатах.

## 4. Codemagic: приложение и интеграция

1. [codemagic.io](https://codemagic.io) → вход через GitHub → Add application → репозиторий `zeus` → тип проекта Flutter, настройка через `codemagic.yaml`.
2. Integrations (Team settings, а на личном аккаунте — User settings) → Developer Portal → Manage keys → Add key:
   - App Store Connect API key name: **`ZEUS ASC API key`** (символ в символ, на это имя ссылается `codemagic.yaml`);
   - Issuer ID, Key ID, файл `.p8`.

## 5. Подпись: сертификат и профиль

1. Codemagic → Team settings → codemagic.yaml settings → Code signing identities → **iOS certificates** → Generate certificate: тип Apple Distribution, ключ `ZEUS ASC API key`, reference name `zeus_distribution`. Скачайте `.p12` с паролем и сохраните в менеджер паролей, Codemagic показывает его один раз. У Apple не больше трёх Distribution-сертификатов на аккаунт.
2. **Владелец:** developer.apple.com → Profiles → «+» → Distribution → **App Store Connect** → App ID `kz.zeus.app` → сертификат из пункта 1 (уже есть в списке) → имя `ZEUS App Store` → Generate.
3. Codemagic → Code signing identities → **iOS provisioning profiles** → Fetch profiles → выбрать `ZEUS App Store` → reference name `zeus_app_store` → Download selected.

## 6. Переменные

Codemagic → приложение `zeus` → Environment variables → группа **`zeus_ios`**:

| Переменная | Значение | Secure |
| --- | --- | --- |
| `APP_STORE_APPLE_ID` | Apple ID приложения из шага 2 | нет |
| `DGIS_KEY` | содержимое `dgissdk.key` целиком, как есть | да |

## 7. Сборка

1. Изменения из `codemagic.yaml` должны быть в `main`.
2. Codemagic → `zeus` → Start new build → ветка `main` → workflow **iOS staging → TestFlight (manual)** → Start.
3. Сборка идёт 25–40 минут: зависимости, тесты, подпись, IPA, загрузка в App Store Connect. Номер сборки ставится сам, следующим после последнего в TestFlight; версия берётся из `version` в `apps/mobile/pubspec.yaml`.

Если сборка упала:

| Шаг | Сообщение | Что делать |
| --- | --- | --- |
| Build number | `add APP_STORE_APPLE_ID …` | нет группы `zeus_ios` или переменной (шаг 6) |
| Signing | `No matching profiles found` | профиль не скачан в Codemagic или он не App Store (шаг 5) |
| Build IPA | `add DGIS_KEY …` | шаг 6 |
| Build IPA | ошибка `pod install` | приложите лог из артефактов `xcodebuild_logs` к задаче F |
| Publishing | `Authentication credentials are missing or invalid` | у ключа не та роль или неверные Issuer/Key ID (шаги 3–4) |

## 8. TestFlight

1. App Store Connect → приложение → TestFlight. Сборка 5–30 минут в статусе Processing, потом готова к тестированию. Вопрос о шифровании не появится: ответ записан в `Info.plist` (`ITSAppUsesNonExemptEncryption = false`, только HTTPS).
2. **Внутренние тестировщики** (без ревью Apple, до 100 человек): Users and Access → «+» → пользователь с любой ролью. TestFlight → Internal Testing → «+» → группа `Команда` → добавить людей, включить Automatic Distribution: новые сборки будут приходить сами.
3. **Внешние тестировщики**, например заказчик без доступа к App Store Connect: External Testing → группа → добавить сборку → заполнить Test Information (описание, e-mail для отзывов). В Sign-in Information: вход по номеру телефона, на staging код из SMS всегда `000000` ([ADR-0014](../adr/0014-sms-gateway.md)). Первая сборка проходит Beta App Review — обычно за сутки. Для внешних групп лучше сначала заменить иконку (см. «Ограничения»).
4. Тестировщик ставит из App Store приложение **TestFlight**, принимает приглашение из письма и устанавливает ZEUS.

## 9. Проверка на iPhone

Онбординг → вход по номеру (`000000`) → на карте есть станции → карточка станции → QR-сканер спрашивает доступ к камере → геолокация спрашивает доступ.
Если карта показывает ошибку, ключ 2ГИС не подходит к `kz.zeus.app` на iOS.

## Ограничения первой сборки

- **Иконка** — стандартная иконка Flutter. Для TestFlight подходит, для App Store нужна своя: 1024×1024 без прозрачности, кладётся в `apps/mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset`.
- **Push на iOS выключен** ([`push_messaging.dart`](../../apps/mobile/lib/app/push/push_messaging.dart)): нужны APNs-ключ в Firebase, `GoogleService-Info.plist` и capability Push Notifications — отдельная задача ([план](../implementation_plan.md), Н8).
- Экран запуска пока белый: нативный launch screen делается при подготовке релиза ([auth](../specs/auth.md#онбординг)).
