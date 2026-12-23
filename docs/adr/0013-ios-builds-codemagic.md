# ADR-0013: iOS-сборки в Codemagic

- **Статус:** Accepted
- **Дата:** Д1
- **Авторы:** F

## Контекст

У команды нет macOS-машины. Нужны сборки iOS для TestFlight с первых недель.

## Решение

- iOS: Codemagic (`codemagic.yaml`), автоматическая подпись через App Store Connect API key, публикация в TestFlight на каждый тег `mobile-v*` и вручную.
- Android и Web (админка): GitHub Actions.
- Версия: `pubspec.yaml` `version: x.y.z+build`. Build number на iOS — следующий после последнего в TestFlight, на Android — номер запуска CI.
- На iOS нет Xcode-флейворов: одно приложение `kz.zeus.app`, API выбирает точка входа (`main_staging.dart` в `ios-staging`, `main_prod.dart` в `ios-release`). Без Mac схемы и конфигурации Xcode не проверить, а отдельные staging-приложения в TestFlight не нужны (уточнено 2026-12-23).

## Последствия

- Расход Codemagic ~400 мин/мес — заложен в «Расходники».
- Отладка на iOS — через TestFlight и BrowserStack.
