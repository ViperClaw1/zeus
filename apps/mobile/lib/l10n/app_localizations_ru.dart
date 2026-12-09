// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'ZEUS';

  @override
  String get errorNetwork => 'Нет подключения к интернету';

  @override
  String get errorUnknown => 'Что-то пошло не так. Попробуйте ещё раз';

  @override
  String get retry => 'Повторить';

  @override
  String get next => 'Далее';

  @override
  String get logout => 'Выйти';

  @override
  String get phoneTitle => 'Введите номер телефона';

  @override
  String get phoneTitlePartner => 'Вход для партнёров';

  @override
  String get phoneSubtitle => 'Мы отправим Вам код для подтверждения';

  @override
  String get switchToPartner => 'Я партнёр';

  @override
  String get switchToClient => 'Я клиент';

  @override
  String get termsPrefix => 'Я согласен с ';

  @override
  String get termsLink => 'условиями использования';

  @override
  String get termsTitle => 'Условия использования';

  @override
  String get comingSoon => 'Coming soon...';

  @override
  String get codeTitle => 'Введите код подтверждения';

  @override
  String codeSubtitle(String phone) {
    return 'Код отправлен на номер $phone';
  }

  @override
  String get changeNumber => 'Изменить номер';

  @override
  String resendIn(int seconds) {
    return 'Повторная отправка смс через $seconds сек';
  }

  @override
  String get noCode => 'Не получили код?';

  @override
  String get resend => 'Отправить повторно';

  @override
  String get errorOtpInvalid => 'Код введен неверно';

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
  String get errorPartnerNotFound => 'Номер не зарегистрирован как партнёр';

  @override
  String get errorForbidden => 'Нет доступа';

  @override
  String get partnerHome => 'Кабинет партнёра появится здесь';

  @override
  String powerKw(int kw) {
    return '$kw кВт';
  }

  @override
  String stationAvailability(int free, int total, int kw) {
    return 'Свободно $free из $total · до $kw кВт';
  }

  @override
  String get stationOffline => 'Нет связи';

  @override
  String get openIn2gis => 'Открыть в 2ГИС';

  @override
  String get mapUnavailable => 'Карта временно недоступна';
}
