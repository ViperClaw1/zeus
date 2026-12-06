# ADR-0013: iOS-сборки в Codemagic

- **Статус:** Accepted
- **Дата:** Д1
- **Авторы:** F

## Контекст

У команды нет macOS-машины. Нужны сборки iOS для TestFlight с первых недель.

## Решение

- iOS: Codemagic (`codemagic.yaml`), автоматическая подпись через App Store Connect API key, публикация в TestFlight на каждый тег `mobile-v*` и вручную.
- Android и Web (админка): GitHub Actions.
- Версия: `pubspec.yaml` `version: x.y.z+build`, build number = номер запуска CI.

## Последствия

- Расход Codemagic ~400 мин/мес — заложен в «Расходники».
- Отладка на iOS — через TestFlight и BrowserStack.
