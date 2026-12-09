// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'ZEUS';

  @override
  String get errorNetwork => 'Интернет байланысы жоқ';

  @override
  String get errorUnknown => 'Бірдеңе дұрыс болмады. Қайталап көріңіз';

  @override
  String get retry => 'Қайталау';

  @override
  String get next => 'Әрі қарай';

  @override
  String get logout => 'Шығу';

  @override
  String get phoneTitle => 'Телефон нөмірін енгізіңіз';

  @override
  String get phoneTitlePartner => 'Серіктестерге кіру';

  @override
  String get phoneSubtitle => 'Біз сізге растау кодын жібереміз';

  @override
  String get switchToPartner => 'Мен серіктеспін';

  @override
  String get switchToClient => 'Мен клиентпін';

  @override
  String get termsPrefix => 'Мен ';

  @override
  String get termsLink => 'пайдалану шарттарымен келісемін';

  @override
  String get termsTitle => 'Пайдалану шарттары';

  @override
  String get comingSoon => 'Coming soon...';

  @override
  String get codeTitle => 'Растау кодын енгізіңіз';

  @override
  String codeSubtitle(String phone) {
    return 'Код $phone нөміріне жіберілді';
  }

  @override
  String get changeNumber => 'Нөмірді өзгерту';

  @override
  String resendIn(int seconds) {
    return 'СМС-ті қайта жіберу $seconds сек кейін';
  }

  @override
  String get noCode => 'Код келмеді ме?';

  @override
  String get resend => 'Қайта жіберу';

  @override
  String get errorOtpInvalid => 'Код қате енгізілді';

  @override
  String get errorOtpExpired => 'Кодтың мерзімі өтті, жаңасын сұраңыз';

  @override
  String errorOtpLocked(int minutes) {
    return 'Нөмір $minutes минутқа бұғатталды';
  }

  @override
  String errorRateLimited(int seconds) {
    return 'Әрекет тым көп. $seconds сек кейін қайталаңыз';
  }

  @override
  String get errorPartnerNotFound => 'Нөмір серіктес ретінде тіркелмеген';

  @override
  String get errorForbidden => 'Қолжетімділік жоқ';

  @override
  String get partnerHome => 'Серіктес кабинеті осында болады';

  @override
  String powerKw(int kw) {
    return '$kw кВт';
  }

  @override
  String stationAvailability(int free, int total, int kw) {
    return '$total ішінен $free бос · $kw кВт дейін';
  }

  @override
  String get stationOffline => 'Байланыс жоқ';

  @override
  String get openIn2gis => '2ГИС-те ашу';

  @override
  String get mapUnavailable => 'Карта уақытша қолжетімсіз';
}
