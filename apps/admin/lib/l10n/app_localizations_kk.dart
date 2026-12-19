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
  String get roleAccountant => 'Бухгалтер';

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
  String get toFinance => 'Қаржыға';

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

  @override
  String stationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станция',
    );
    return '$_temp0';
  }

  @override
  String get searchStations => 'Іздеу: нөмір, атауы, мекенжай';

  @override
  String get kpiTotal => 'Барлық станция';

  @override
  String get kpiActive => 'Қазір белсенді';

  @override
  String kpiCharging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зарядтап жатыр',
    );
    return '$_temp0';
  }

  @override
  String get kpiFaulty => 'Ақаулы';

  @override
  String get kpiAttention => 'Қате немесе байланыс жоқ';

  @override
  String get allStations => 'Барлық станциялар';

  @override
  String get tabAll => 'Барлығы';

  @override
  String get stateOnline => 'Онлайн';

  @override
  String get stateCharging => 'Зарядтап жатыр';

  @override
  String get tabCharging => 'Зарядтауда';

  @override
  String get stateOffline => 'Офлайн';

  @override
  String get stateError => 'Қате';

  @override
  String get stateDisabled => 'Өшірулі';

  @override
  String get tabDisabled => 'Өшірулі';

  @override
  String get colStation => 'Станция';

  @override
  String get colStatus => 'Күйі';

  @override
  String get colConnectors => 'Бос / барлығы';

  @override
  String get colPower => 'Қуаты';

  @override
  String get colTariff => 'Тариф';

  @override
  String get colOwner => 'Иесі';

  @override
  String get colEnabled => 'Қосулы';

  @override
  String get colActions => 'Әрекеттер';

  @override
  String get disabledHint =>
      'Өшірулі станция зарядтауды қабылдамайды. Клиент қосымшасында ол «Қолжетімсіз» белгісі бар сұр түйреуішпен көрсетіледі.';

  @override
  String powerKw(int power) {
    return '$power кВт';
  }

  @override
  String tariffPerKwh(String price) {
    return '$price/кВт·сағ';
  }

  @override
  String get ownerPartner => 'Серіктес';

  @override
  String shownOf(int shown, int total) {
    return '$total станцияның $shown көрсетілген';
  }

  @override
  String get prevPage => 'Алдыңғы бет';

  @override
  String get nextPage => 'Келесі бет';

  @override
  String get reset => 'Қайта жүктеу';

  @override
  String resetTitle(String number) {
    return '$number қайта жүктелсін бе?';
  }

  @override
  String get resetText => 'Станция 1–2 минут қолжетімсіз болады.';

  @override
  String resetCharging(int count, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Қазір $count зарядтау жүріп жатыр ($details) — олар аяқталады, клиенттер чек алады.',
    );
    return '$_temp0';
  }

  @override
  String get cancel => 'Болдырмау';

  @override
  String chargeOnConnector(int number, int minutes) {
    return '$number-қосқыш, $minutes мин';
  }

  @override
  String chargeMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String resetAccepted(String number) {
    return '$number қайта жүктелуде';
  }

  @override
  String resetRejected(String number, String reason) {
    return '$number: станция бас тартты ($reason)';
  }

  @override
  String resetFailed(String number) {
    return '$number: станция жауап бермеді, кейінірек көріңіз';
  }

  @override
  String get errorStationOffline => 'Станцияда байланыс жоқ';

  @override
  String get nothingFound => 'Станциялар табылмады';

  @override
  String get nothingFoundText =>
      'Сұрауды, сүзгілерді немесе қойындыны өзгертіңіз.';

  @override
  String get retry => 'Қайталау';

  @override
  String get filters => 'Сүзгілер';

  @override
  String get resetAll => 'Барлығын тазалау';

  @override
  String get resetFilters => 'Тазалау';

  @override
  String get close => 'Жабу';

  @override
  String get filterOwner => 'Иесі';

  @override
  String get ownerPartners => 'Серіктестер';

  @override
  String get filterType => 'Қосқыш түрі';

  @override
  String get filterMore => 'Қосымша';

  @override
  String get filterBarrier => 'Шлагбаум бар';

  @override
  String get filterBarrierHint => 'Қоңырау арқылы кіру';

  @override
  String get filterIdleFee => 'Тұрып қалу ақысы қосулы';

  @override
  String get filterShowDisabled => 'Өшірулілерді көрсету';

  @override
  String get allPartners => 'Барлық серіктестер';

  @override
  String partnerStations(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станция',
    );
    return '$name · $_temp0';
  }

  @override
  String showStations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станцияны көрсету',
      zero: 'Станция жоқ',
    );
    return '$_temp0';
  }

  @override
  String get quickView => 'Жылдам қарау';

  @override
  String get connectorsTitle => 'Қосқыштар';

  @override
  String get infoTitle => 'Ақпарат';

  @override
  String chargingOf(int charging, int total) {
    return 'Зарядтауда · $total ішінен $charging';
  }

  @override
  String get linkOk => 'Байланыста';

  @override
  String get connAvailable => 'Бос';

  @override
  String get connOccupied => 'Бос емес';

  @override
  String get connCharging => 'Зарядтауда';

  @override
  String get connFaulted => 'Қате';

  @override
  String get connUnavailable => 'Қолжетімсіз';

  @override
  String get connOffline => 'Байланыс жоқ';

  @override
  String offlineTitle(String number) {
    return '$number байланыста емес';
  }

  @override
  String get offlineText => 'Қосқыштардың күйі өзекті болмауы мүмкін.';

  @override
  String get financeSubtitle =>
      'Жалпы табыс, тұтыну және станциялар бойынша табыс';

  @override
  String periodName(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'Күн',
        'week': 'Апта',
        'month': 'Ай',
        'other': 'Жыл',
      },
    );
    return '$_temp0';
  }

  @override
  String get pickDate => 'Күнді таңдау';

  @override
  String trendToPrevious(String percent, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'Алдыңғы күнге',
        'week': 'Өткен аптаға',
        'month': 'Өткен айға',
        'other': 'Өткен жылға',
      },
    );
    return '$_temp0 қарағанда $percent%';
  }

  @override
  String kpiRevenue(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'Бір күндегі жалпы табыс',
        'week': 'Бір аптадағы жалпы табыс',
        'month': 'Бір айдағы жалпы табыс',
        'other': 'Бір жылдағы жалпы табыс',
      },
    );
    return '$_temp0';
  }

  @override
  String get kpiToday => 'Бүгінгі табыс';

  @override
  String get kpiEnergy => 'Сатылған энергия';

  @override
  String get kpiSessions => 'Зарядтау саны';

  @override
  String averageCheck(String amount) {
    return 'Орташа чек $amount';
  }

  @override
  String energyKwh(String value) {
    return '$value кВт·сағ';
  }

  @override
  String get revenueTitle => 'Жалпы табыс';

  @override
  String byUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Сағат бойынша',
        'day': 'Күн бойынша',
        'other': 'Ай бойынша',
      },
    );
    return '$_temp0';
  }

  @override
  String averageRevenue(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Сағатына орташа',
        'day': 'Күніне орташа',
        'other': 'Айына орташа',
      },
    );
    return '$_temp0';
  }

  @override
  String bestBucket(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Ең жақсы сағат',
        'day': 'Ең жақсы күн',
        'other': 'Ең жақсы ай',
      },
    );
    return '$_temp0';
  }

  @override
  String averageShort(String value) {
    return 'Орт. $value';
  }

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зарядтау',
    );
    return '$_temp0';
  }

  @override
  String get noRevenue => 'Бұл кезеңде табыс жоқ';

  @override
  String get incomeTitle => 'Станциялар бойынша табыс';

  @override
  String get topStations => 'Үздік 5';

  @override
  String get colEnergy => 'Тұтыну';

  @override
  String get colIncome => 'Табыс';

  @override
  String get colShare => 'Табыстағы үлесі';

  @override
  String get incomeHint =>
      'Станцияны басыңыз: шығындар, серіктес үлесі, айды жабу';

  @override
  String get prevMonth => 'Алдыңғы ай';

  @override
  String get nextMonth => 'Келесі ай';

  @override
  String get monthOpen => 'Алдын ала';

  @override
  String monthClosedAt(String date) {
    return '$date жабылды';
  }

  @override
  String get monthRevenue => 'Бір айдағы түсім';

  @override
  String get opexTitle => 'Станция шығындары';

  @override
  String get opexEmpty => 'Бұл айда шығын әлі жоқ';

  @override
  String get opexTotal => 'Барлық шығын';

  @override
  String get opexItem => 'Шығын түрі, мысалы жарнама';

  @override
  String get opexAmount => 'Сома, ₸';

  @override
  String get opexAmountInvalid =>
      'Сома нөлден үлкен, үтірден кейін екі таңбадан аспауы керек';

  @override
  String get opexAdd => 'Қосу';

  @override
  String get opexDelete => 'Шығынды жою';

  @override
  String get opexDeleteTitle => 'Шығынды жою керек пе?';

  @override
  String get delete => 'Жою';

  @override
  String get partnerShare => 'Серіктес үлесі';

  @override
  String get shareBase => 'Түсімнен шығынды шегергенде';

  @override
  String get partnerRate => 'Серіктес мөлшерлемесі';

  @override
  String get shareToAccrue => 'Есептелетін сома';

  @override
  String get shareAccrued => 'Есептелді';

  @override
  String get closeMonth => 'Айды жабу';

  @override
  String closeMonthTitle(String month) {
    return 'Айды жабу керек пе: $month?';
  }

  @override
  String closeMonthText(String station, String share) {
    return '$station: серіктеске $share есептеледі. Жабуды қайтару мүмкін емес, бұл айдың шығындары енді өзгермейді.';
  }

  @override
  String get closeBlockZeus =>
      'ZEUS станциясы: серіктес үлесі жоқ, айды жабу қажет емес';

  @override
  String get closeBlockRunning => 'Ай аяқталғаннан кейін жабуға болады';

  @override
  String get closeBlockNoOpex => 'Шығындарды енгізіңіз: оларсыз ай жабылмайды';

  @override
  String get errorMonthClosed => 'Ай жабылған, шығындарды өзгертуге болмайды';

  @override
  String get partnersTitle => 'Серіктестерге төлемдер';

  @override
  String get partnersHint =>
      'Бүгінгі қарыз. Серіктесті басыңыз: деректемелер, төлемді жазу, тарих';

  @override
  String get partnersEmpty => 'Серіктес станциялары әзірге жоқ';

  @override
  String stationsOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станция',
    );
    return '$_temp0';
  }

  @override
  String lastPayout(String date) {
    return 'Соңғысы: $date';
  }

  @override
  String get owed => 'Төленуге тиіс';

  @override
  String owedAmount(String amount) {
    return 'Төленуге тиіс $amount';
  }

  @override
  String get nothingOwed =>
      'Қарыз жоқ. Ол станция айы жабылғаннан кейін пайда болады';

  @override
  String get requisites => 'Деректемелер';

  @override
  String get requisitesEmpty =>
      'Деректемелер толтырылмаған, оларды әкімші енгізеді';

  @override
  String get requisitesFailed => 'Деректемелерді жүктеу мүмкін болмады';

  @override
  String get reqCompany => 'Алушы';

  @override
  String get reqTaxId => 'БСН / СТН';

  @override
  String get reqBank => 'Банк';

  @override
  String get reqAccount => 'Шот';

  @override
  String get reqContract => 'Шарт';

  @override
  String get newPayout => 'Жаңа төлем';

  @override
  String get payoutReference => 'Төлем тапсырмасының №';

  @override
  String paidOn(String date) {
    return '$date аударылды';
  }

  @override
  String get recordPayout => 'Төлемді жазу';

  @override
  String get recordPayoutTitle => 'Төлемді жазу керек пе?';

  @override
  String recordPayoutText(
    String partner,
    String amount,
    String reference,
    String date,
  ) {
    return '$partner: $amount, $date күнгі № $reference тапсырма. Жазбаны өзгертуге немесе жоюға болмайды. ZEUS ақша аудармайды, аударым банкте жасалып қойған болуы керек.';
  }

  @override
  String get payoutsHistory => 'Төлемдер тарихы';

  @override
  String get payoutsEmpty => 'Төлемдер әлі болған жоқ';

  @override
  String payoutLine(String date, String reference) {
    return '$date · № $reference';
  }

  @override
  String get errorPayoutExceedsOwed => 'Сома серіктес алдындағы қарыздан көп';

  @override
  String get errorPayoutDuplicate => 'Бұл нөмірлі тапсырма енгізіліп қойған';
}
