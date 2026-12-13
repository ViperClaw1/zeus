// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'ZEUS Admin';

  @override
  String get panelSubtitle => 'Админ-панель';

  @override
  String get navSection => 'Управление';

  @override
  String get navStations => 'Станции';

  @override
  String get navUsers => 'Пользователи';

  @override
  String get navFinance => 'Финансы и аналитика';

  @override
  String get navLed => 'LED-экраны';

  @override
  String get navCameras => 'СБ · Камеры';

  @override
  String get navSupport => 'Техподдержка';

  @override
  String get navSettings => 'Настройки';

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get stationsSubtitle => 'Мониторинг и управление зарядными станциями';
}
