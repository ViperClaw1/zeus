# Runbook: релиз мобильного приложения

1. Обновить `version` в `apps/mobile/pubspec.yaml` (semver; build number проставляет CI).
2. Changelog в `apps/mobile/CHANGELOG.md`.
3. Тег `mobile-vX.Y.Z` → Codemagic собирает iOS (TestFlight), GitHub Actions — Android AAB (internal testing). Первая настройка Apple и Codemagic и сборки на staging — [ios-testflight.md](ios-testflight.md).
4. Регресс по чек-листу: вход клиента/партнёра, карта и карточка станции, старт/стоп зарядки, пополнение, push, чат.
5. App Store Connect: демо-аккаунты клиента и партнёра в Review Notes, описание, скриншоты RU/KK, политика конфиденциальности, удаление аккаунта.
6. Подача на ревью. Крайний срок первой подачи — Д90.
