# ADR-0011: Архитектура Flutter-кода

- **Статус:** Accepted
- **Дата:** Д1
- **Авторы:** F

## Решение

- Feature-first: `lib/features/<feature>/{data,domain,presentation}`.
- Состояние — Riverpod 2 (`riverpod_generator`, `AsyncNotifier`), без глобальных синглтонов.
- Навигация — go_router, redirect по роли и статусу авторизации.
- Модели — freezed + json_serializable в `zeus_core`; DTO из `zeus_api` маппятся в доменные модели в `data`.
- Ошибки — sealed `AppFailure`, UI показывает их через общий `ErrorView` из `zeus_ui`.
- Локализация — `flutter_localizations` + ARB, языки `ru`, `kk` (en — позже).
- Тесты — unit для notifier/репозиториев, widget для экранов с логикой, golden для `zeus_ui`, Patrol для ключевых сценариев (вход, зарядка, пополнение).

## Последствия

- Новый экран без провайдера и теста не проходит ревью (правило в `.cursor/rules/flutter.mdc` и skill `flutter-feature`).
