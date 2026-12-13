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

  @override
  String get logout => 'Выйти';

  @override
  String get errorNetwork => 'Нет подключения к интернету';

  @override
  String get errorUnknown => 'Что-то пошло не так. Попробуйте ещё раз';

  @override
  String get errorOtpInvalid => 'Код введён неверно';

  @override
  String get errorOtpExpired => 'Код истёк, запросите новый';

  @override
  String errorOtpLocked(int minutes) {
    return 'Номер заблокирован на $minutes мин';
  }

  @override
  String errorRateLimited(int seconds) {
    return 'Слишком много попыток. Повторите через $seconds сек';
  }

  @override
  String get errorNotAdmin => 'Вход только для сотрудников ZEUS';

  @override
  String get loginHeadline => 'Управляйте\nсетью зарядных станций';

  @override
  String get loginTagline =>
      'Станции, пользователи, финансы, LED-экраны\nи камеры — в одной панели ZEUS Energy.';

  @override
  String get loginBadge => 'Админ-панель';

  @override
  String get phoneTitle => 'Введите номер телефона';

  @override
  String get phoneSubtitle => 'Мы отправим SMS с кодом для входа';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get phoneHint => 'Вход доступен только сотрудникам ZEUS';

  @override
  String get getCode => 'Получить код';

  @override
  String get back => 'Назад';

  @override
  String get codeTitle => 'Введите код подтверждения';

  @override
  String codeSentTo(String phone) {
    return 'Отправили SMS на $phone';
  }

  @override
  String get changeNumber => 'Изменить номер';

  @override
  String get resendIn => 'Повторная отправка SMS через';

  @override
  String get resend => 'Отправить код повторно';

  @override
  String get signIn => 'Войти';

  @override
  String get codeWarning =>
      'Никому не сообщайте код — сотрудники ZEUS его не спрашивают';

  @override
  String copyright(int year) {
    return '© $year ZEUS Energy';
  }

  @override
  String get comingSoonTitle => 'Раздел появится позже';

  @override
  String get comingSoonText =>
      'Мы уже работаем над ним. Пока можно управлять станциями.';

  @override
  String get toStations => 'К станциям';

  @override
  String get notFoundTitle => 'Страница не найдена';

  @override
  String get notFoundSubtitle => 'Ошибка 404';

  @override
  String get notFoundHeadline => 'Похоже, эта станция разрядилась';

  @override
  String get notFoundText =>
      'Страница не существует или была перемещена. Проверьте адрес или вернитесь к списку станций.';

  @override
  String get profileMenu => 'Меню профиля';
}
