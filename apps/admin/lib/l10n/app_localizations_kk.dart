// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'ZEUS Admin';

  @override
  String get panelSubtitle => 'Әкімші панелі';

  @override
  String get navSection => 'Басқару';

  @override
  String get navStations => 'Станциялар';

  @override
  String get navUsers => 'Пайдаланушылар';

  @override
  String get navFinance => 'Қаржы және талдау';

  @override
  String get navLed => 'LED-экрандар';

  @override
  String get navCameras => 'Қауіпсіздік · Камералар';

  @override
  String get navSupport => 'Техникалық қолдау';

  @override
  String get navSettings => 'Баптаулар';

  @override
  String get roleAdmin => 'Әкімші';

  @override
  String get stationsSubtitle => 'Зарядтау станцияларын бақылау және басқару';

  @override
  String get logout => 'Шығу';

  @override
  String get errorNetwork => 'Интернет байланысы жоқ';

  @override
  String get errorUnknown => 'Бірдеңе дұрыс болмады. Қайталап көріңіз';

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
    return 'Әрекет тым көп. $seconds секундтан кейін қайталаңыз';
  }

  @override
  String get errorNotAdmin => 'Кіру тек ZEUS қызметкерлеріне арналған';

  @override
  String get loginHeadline => 'Зарядтау станциялары\nжелісін басқарыңыз';

  @override
  String get loginTagline =>
      'Станциялар, пайдаланушылар, қаржы, LED-экрандар\nжәне камералар — ZEUS Energy бір панелінде.';

  @override
  String get loginBadge => 'Әкімші панелі';

  @override
  String get phoneTitle => 'Телефон нөмірін енгізіңіз';

  @override
  String get phoneSubtitle => 'Кіру коды бар SMS жібереміз';

  @override
  String get phoneLabel => 'Телефон нөмірі';

  @override
  String get phoneHint => 'Кіру тек ZEUS қызметкерлеріне қолжетімді';

  @override
  String get getCode => 'Код алу';

  @override
  String get back => 'Артқа';

  @override
  String get codeTitle => 'Растау кодын енгізіңіз';

  @override
  String codeSentTo(String phone) {
    return 'SMS $phone нөміріне жіберілді';
  }

  @override
  String get changeNumber => 'Нөмірді өзгерту';

  @override
  String get resendIn => 'SMS қайта жіберу';

  @override
  String get resend => 'Кодты қайта жіберу';

  @override
  String get signIn => 'Кіру';

  @override
  String get codeWarning =>
      'Кодты ешкімге айтпаңыз — ZEUS қызметкерлері оны сұрамайды';

  @override
  String copyright(int year) {
    return '© $year ZEUS Energy';
  }

  @override
  String get comingSoonTitle => 'Бөлім кейінірек пайда болады';

  @override
  String get comingSoonText =>
      'Біз оның үстінде жұмыс істеп жатырмыз. Әзірге станцияларды басқаруға болады.';

  @override
  String get toStations => 'Станцияларға';

  @override
  String get notFoundTitle => 'Бет табылмады';

  @override
  String get notFoundSubtitle => 'Қате 404';

  @override
  String get notFoundHeadline => 'Бұл станцияның заряды таусылған сияқты';

  @override
  String get notFoundText =>
      'Бет жоқ немесе басқа жерге көшірілген. Мекенжайды тексеріңіз немесе станциялар тізіміне оралыңыз.';

  @override
  String get profileMenu => 'Профиль мәзірі';
}
