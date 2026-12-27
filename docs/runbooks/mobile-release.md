# Runbook: релиз мобильного приложения

1. Обновить `version` в `apps/mobile/pubspec.yaml` (semver; build number проставляет CI).
2. Changelog в `apps/mobile/CHANGELOG.md`.
3. Тег `mobile-vX.Y.Z` → Codemagic собирает iOS (TestFlight), GitHub Actions — Android AAB (internal testing). Первая настройка Apple и Codemagic и сборки на staging — [ios-testflight.md](ios-testflight.md); Google Play, ключ загрузки и первая ручная загрузка AAB — [google-play.md](google-play.md).
4. Регресс по чек-листу: вход клиента/партнёра, карта и карточка станции, старт/стоп зарядки, пополнение, push, чат.
5. App Store Connect: демо-аккаунты клиента и партнёра в Review Notes, описание, скриншоты RU/KK, политика конфиденциальности, удаление аккаунта.
6. Google Play Console: App content (политика, доступ для ревью с демо-аккаунтами, Data safety, возрастной рейтинг, ссылка на удаление аккаунта), карточка RU/KK — [google-play.md](google-play.md#7-содержимое-приложения-policy--app-content). Production — `mobile-release.yml` вручную с `track: production`, затем выкатка в консоли.
7. Подача на ревью. Крайний срок первой подачи — Д90; на аккаунте Google Play Personal закрытое тестирование (12 человек, 14 дней) начать не позже Д70.
