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

  @override
  String get roleClient => 'Клиент';

  @override
  String get roleAdminText => 'Толық қолжетімділік';

  @override
  String get rolePartnerText => 'Өз станциялары мен қаржысы';

  @override
  String get roleClientText => 'Зарядтау және баланс';

  @override
  String get roleAccountantText => 'Қаржы және төлемдер';

  @override
  String get usersSubtitle => 'Әкімшілер, серіктестер және клиенттер';

  @override
  String get searchUsers => 'Аты немесе телефоны';

  @override
  String get tabAdmins => 'Әкімшілер';

  @override
  String get tabAccountants => 'Бухгалтерлер';

  @override
  String get tabClients => 'Клиенттер';

  @override
  String get addUser => 'Пайдаланушы қосу';

  @override
  String get kpiUsers => 'Барлық пайдаланушы';

  @override
  String get kpiBalances => 'Клиенттер балансы';

  @override
  String kpiAverage(String amount) {
    return 'Орт. $amount';
  }

  @override
  String get allUsers => 'Барлық пайдаланушылар';

  @override
  String get colUser => 'Пайдаланушы';

  @override
  String get colRole => 'Рөлі';

  @override
  String get colPhone => 'Телефон';

  @override
  String get colBalance => 'Баланс';

  @override
  String get colCharges => 'Зарядтау';

  @override
  String get colRegistered => 'Тіркелген күні';

  @override
  String get userActive => 'Белсенді';

  @override
  String get userBlocked => 'Бұғатталған';

  @override
  String get usersNotFound => 'Пайдаланушылар табылмады';

  @override
  String get usersNotFoundText => 'Сұрауды немесе қойындыны өзгертіңіз.';

  @override
  String usersShown(int shown, int total) {
    return '$total ішінен $shown көрсетілді';
  }

  @override
  String get edit => 'Өңдеу';

  @override
  String get save => 'Сақтау';

  @override
  String get newUser => 'Жаңа пайдаланушы';

  @override
  String get newUserHint =>
      'Рөлді таңдап, деректерді толтырыңыз. Рөлді кейін өзгертуге болмайды';

  @override
  String get userName => 'Аты-жөні немесе компания';

  @override
  String get userNameHint => 'Кейін толтыруға болады';

  @override
  String get userPhone => 'Кіруге арналған телефон';

  @override
  String get userPhoneInvalid =>
      'Қазақстан (+7) немесе Қырғызстан (+996) нөмірі толық';

  @override
  String addRole(String role) {
    String _temp0 = intl.Intl.selectLogic(
      role,
      {
        'admin': 'Әкімші қосу',
        'partner': 'Серіктес қосу',
        'accountant': 'Бухгалтер қосу',
        'other': 'Клиент қосу',
      },
    );
    return '$_temp0';
  }

  @override
  String get editUser => 'Пайдаланушы деректері';

  @override
  String get userBlockedText =>
      'Кіруге болмайды, ашық сеанс 15 минут ішінде жабылады. Жүріп жатқан зарядтау тоқтамайды';

  @override
  String deleteUserTitle(String name) {
    return 'Жою: $name?';
  }

  @override
  String deleteUserText(String role) {
    String _temp0 = intl.Intl.selectLogic(
      role,
      {
        'client':
            'Аккаунт қалпына келтірілмейтіндей жойылады. Зарядтаулары станциялар тарихында қалады.',
        'other': 'Аккаунт қалпына келтірілмейтіндей жойылады.',
      },
    );
    return '$_temp0';
  }

  @override
  String get errorUserExists =>
      'Бұл нөмірде осындай рөлі бар аккаунт бұрыннан бар';

  @override
  String get errorBalanceNotZero => 'Жоюға болмайды: шотта ақша бар';

  @override
  String get errorPartnerHasHistory =>
      'Жоюға болмайды: серіктестің станциялары, есептеулері немесе төлемдері бар. Оны бұғаттауға болады';

  @override
  String get errorCannotChangeSelf =>
      'Өз аккаунтыңызды бұғаттауға немесе жоюға болмайды';

  @override
  String get backToUsers => 'Пайдаланушыларға';

  @override
  String get userNotFound => 'Пайдаланушы табылмады. Мүмкін, ол жойылған';

  @override
  String get block => 'Бұғаттау';

  @override
  String get unblock => 'Бұғаттан шығару';

  @override
  String blockUserTitle(String name) {
    return 'Бұғаттау: $name?';
  }

  @override
  String get kpiConsumed => 'Тұтынылды';

  @override
  String get kpiSpent => 'Жұмсалды';

  @override
  String get kpiAverageCharge => 'Орташа сессия';

  @override
  String get chargingNow => 'Қазір зарядталуда';

  @override
  String connectorNumber(int number) {
    return 'коннектор $number';
  }

  @override
  String chargeSince(String time) {
    return '$time бастап';
  }

  @override
  String batteryPercent(int percent) {
    return 'батарея $percent%';
  }

  @override
  String get chargesTitle => 'Зарядтау тарихы';

  @override
  String get chargesEmpty => 'Зарядтау әлі болған жоқ';

  @override
  String get showMore => 'Тағы көрсету';

  @override
  String get colDate => 'Күні';

  @override
  String get colConnector => 'Коннектор';

  @override
  String get colTime => 'Уақыты';

  @override
  String get colAmount => 'Сомасы';

  @override
  String get chargeActive => 'Жүріп жатыр';

  @override
  String get chargeCompleted => 'Аяқталды';

  @override
  String get chargeInterrupted => 'Үзілді';

  @override
  String get fill => 'Толтыру';

  @override
  String get partnerReqEmpty =>
      'Деректемелер толтырылмаған: бухгалтер төлемді қайда аударарын білмейді, ал серіктес шарт талаптарын көрмейді';

  @override
  String get partnerReqTitle => 'Серіктестің деректемелері';

  @override
  String get partnerReqHint =>
      'Серіктес оларды қолданбада көреді. Өзгеріс аудит журналына жазылады';

  @override
  String get reqContact => 'Байланыс тұлғасы';

  @override
  String get reqEmail => 'Email';

  @override
  String get reqContractNumber => 'Шарт нөмірі';

  @override
  String get contractFrom => 'Шарттың басталуы';

  @override
  String get contractTo => 'Шарттың аяқталуы';

  @override
  String get contractOpenEnded => 'Мерзімсіз';

  @override
  String get makeOpenEnded => 'Мерзімсіз ету';

  @override
  String get taxIdInvalid => '12 сан (БСН) немесе 14 сан (ИНН)';

  @override
  String get emailInvalid => 'Мекенжайды тексеріңіз';

  @override
  String get accountInvalid => '8-ден 34-ке дейін латын әріптері мен сандар';

  @override
  String get contractToInvalid => 'Шарттың басталуынан бұрын';

  @override
  String get documentsTitle => 'Құжаттар';

  @override
  String get documentsEmpty =>
      'Құжаттар әлі жоқ. Шартты PDF түрінде жүктеңіз, 10 МБ дейін';

  @override
  String get uploadPdf => 'PDF жүктеу';

  @override
  String get newDocument => 'Жаңа құжат';

  @override
  String get documentName => 'Атауы';

  @override
  String get upload => 'Жүктеу';

  @override
  String documentSize(String size) {
    return '$size МБ';
  }

  @override
  String get deleteDocumentTitle => 'Құжатты жою керек пе?';

  @override
  String deleteDocumentText(String title) {
    return '«$title» серіктестің қолданбасынан жоғалады. Файлды қалпына келтіру мүмкін емес.';
  }

  @override
  String get errorUnsupportedDocument => 'PDF файлы керек';

  @override
  String get errorPayloadTooLarge => 'Файл тым үлкен';

  @override
  String get errorStorageUnavailable =>
      'Файл қоймасы қолжетімсіз. Кейінірек көріңіз';

  @override
  String get backToStations => 'Станцияларға';

  @override
  String get openStation => 'Станцияны ашу';

  @override
  String get addStation => 'Станция қосу';

  @override
  String get stationNotFound => 'Станция табылмады. Ол жойылған болуы мүмкін';

  @override
  String get stationOn => 'Станция қосулы';

  @override
  String get stationOff => 'Станция өшірулі';

  @override
  String get kpiPower => 'Қуаты';

  @override
  String get kpiChargeTime => 'Зарядтау уақыты';

  @override
  String kpiAverageSession(int minutes) {
    return 'Орташа сессия $minutes мин';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours сағ $minutes мин';
  }

  @override
  String get kpiCompleted => 'Аяқталған зарядтау';

  @override
  String kpiInterrupted(int count) {
    return '$count үзілді';
  }

  @override
  String get consumptionTitle => 'Тұтыну мөлшері';

  @override
  String peakBucket(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Ең жүктелген сағат',
        'day': 'Ең жүктелген күн',
        'other': 'Ең жүктелген ай',
      },
    );
    return '$_temp0';
  }

  @override
  String get noEnergy => 'Бұл кезеңде зарядтау болмады';

  @override
  String get unlockConnector => 'Бұғаттан шығару';

  @override
  String unlockTitle(int number) {
    return '$number-қосқышты бұғаттан шығару керек пе?';
  }

  @override
  String unlockText(String number) {
    return '$number кабельді босатады. Клиент оны суыра алмаса қолданыңыз.';
  }

  @override
  String get unlockCharging => 'Қазір онда зарядтау жүріп жатыр — ол тоқтайды.';

  @override
  String unlockAccepted(String number) {
    return '$number: қосқыш бұғаттан шығарылды';
  }

  @override
  String get stationInfoTitle => 'Станция туралы ақпарат';

  @override
  String get stationNo => 'Станция нөмірі';

  @override
  String get stationName => 'Атауы';

  @override
  String get stationAddress => 'Мекенжайы';

  @override
  String get stationOcppId => 'OCPP ID';

  @override
  String get stationBarrier => 'Шлагбаум';

  @override
  String get barrierNone => 'Жоқ';

  @override
  String get barrierNoNumber => 'Бар, нөмірі әзірге жоқ';

  @override
  String get stationIdleFee => 'Тұрып қалу ақысы';

  @override
  String perMinute(String price) {
    return '$price/мин';
  }

  @override
  String get photosTitle => 'Фото';

  @override
  String get photosEmpty =>
      'Фото әлі жоқ. JPEG, PNG немесе WebP, 5 МБ дейін, 10-нан аспайды';

  @override
  String get photoFailed => 'Фотоны жүктеу мүмкін болмады';

  @override
  String get deletePhotoTitle => 'Фотоны жою керек пе?';

  @override
  String get deletePhotoText =>
      'Клиенттер оны станция картасынан көрмейді. Файлды қалпына келтіру мүмкін емес.';

  @override
  String get newStation => 'Жаңа станция';

  @override
  String stationStep(int step, String title) {
    return '3 қадамның $step-і · $title';
  }

  @override
  String get stepBasic => 'Негізгі';

  @override
  String get stepConnection => 'Қосылу';

  @override
  String nextStep(String title) {
    return 'Әрі қарай · $title';
  }

  @override
  String get createStation => 'Станция құру';

  @override
  String get stationNoInvalid => '1-ден басталатын бүтін сан';

  @override
  String get stationNameHint => 'Мысалы, Манас';

  @override
  String get stationAddressHint => 'Қала, көше, үй';

  @override
  String get stationPoint => 'Координаттар';

  @override
  String get stationPointInvalid =>
      'Ендік пен бойлық үтір арқылы: 43.2380, 76.9450';

  @override
  String get rateInvalid =>
      '0-ден 100-ге дейін, үтірден кейін екі таңбадан аспайды';

  @override
  String get partnersFailed => 'Серіктестерді жүктеу мүмкін болмады';

  @override
  String get stationActiveText =>
      'Өшірілгені картада қалады, бірақ жаңа зарядтауды қабылдамайды';

  @override
  String get addConnector => 'Қосқыш қосу';

  @override
  String connectorNo(int number) {
    return '№ $number';
  }

  @override
  String get connectorType => 'Түрі';

  @override
  String get connectorCurrent => 'Ток';

  @override
  String get connectorPower => 'Қуаты, кВт';

  @override
  String get powerInvalid => '0-ден көп, 1000-ға дейін';

  @override
  String get connectorsHint =>
      'Нөмір — станция ішіндегі қосқыш нөмірі (OCPP connectorId)';

  @override
  String get pricePerKwhLabel => 'Тариф, кВт·ч үшін ₸';

  @override
  String get idleFeeLabel => 'Тұрып қалу, минутына ₸';

  @override
  String get idleFeeHint =>
      'Әзірге тек сақталады: тұрып қалғаны үшін ақша алынбайды';

  @override
  String get optional => 'Міндетті емес';

  @override
  String get ocppIdHint =>
      'Станция баптауындағы chargeBoxId-мен сәйкес келуі керек';

  @override
  String get ocppIdInvalid =>
      '48 таңбаға дейін: латын әріптері, сандар, нүкте, дефис, астын сызу';

  @override
  String get barrierPhonesLabel => 'Шлагбаум телефондары';

  @override
  String get barrierPhonesInvalid => 'Үтір арқылы +7 нөмірлері, 5-ке дейін';

  @override
  String get barrierPhonesHint => 'Үтір арқылы. Нөмірді кейін қосуға болады';

  @override
  String get errorStationExists =>
      'Мұндай нөмірлі немесе OCPP ID-лі станция бар';

  @override
  String get errorConnectorInUse =>
      'Қосқышты алып тастау мүмкін емес: онда зарядтау болған';

  @override
  String get errorUnsupportedPhoto => 'JPEG, PNG немесе WebP фотосы керек';

  @override
  String get menu => 'Мәзір';

  @override
  String get supportSubtitle =>
      'Клиенттер мен серіктестердің өтініштері · 24/7';

  @override
  String get supportOpen => 'Ашық';

  @override
  String get supportClosed => 'Жабық';

  @override
  String get kpiSupportOpen => 'Ашық өтініштер';

  @override
  String get kpiSupportClosed => 'Жабылған өтініштер';

  @override
  String get kpiSupportRating => 'Қолдау бағасы';

  @override
  String kpiSupportRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пікір бойынша',
    );
    return '$_temp0';
  }

  @override
  String get kpiSupportNoRating => 'Әзірге баға жоқ';

  @override
  String get searchTickets => 'Телефон немесе аты бойынша іздеу';

  @override
  String get topicCharging => 'Зарядтау';

  @override
  String get topicPayment => 'Төлем';

  @override
  String get topicOther => 'Басқа';

  @override
  String get ticketOpen => 'Ашық';

  @override
  String get ticketClosed => 'Жабық';

  @override
  String get ticketNoText => 'Мәтінсіз — тек фото';

  @override
  String get ticketsEmpty => 'Өтініштер жоқ';

  @override
  String get ticketsEmptyText => 'Жаңалары осында өздері шығады';

  @override
  String get chatPick => 'Өтінішті таңдаңыз';

  @override
  String get chatPickText =>
      'Жауап пайдаланушыға қолданбаға және push-хабарламамен келеді';

  @override
  String get replyHint => 'Жауап жазыңыз…';

  @override
  String get attachPhoto => 'Фото тіркеу';

  @override
  String get send => 'Жіберу';

  @override
  String get supportEdited => 'өзгертілді';

  @override
  String get supportDeleted => 'Хабарлама жойылды';

  @override
  String get notSentRetry => 'Жіберілмеді · Қайталау';

  @override
  String get userTyping => 'жазып жатыр…';

  @override
  String get today => 'Бүгін';

  @override
  String get yesterday => 'Кеше';

  @override
  String get ticketDetails => 'Өтініш мәліметтері';

  @override
  String ticketCreated(String number, String time) {
    return '$number · $time құрылды';
  }

  @override
  String get detailStatus => 'Күйі';

  @override
  String get detailTopic => 'Санат';

  @override
  String get detailSession => 'Зарядтау';

  @override
  String get detailLast => 'Соңғы хабарлама';

  @override
  String get detailRating => 'Баға';

  @override
  String get detailNoRating => 'Жоқ';

  @override
  String get detailAuthor => 'Авторы';

  @override
  String get openUserCard => 'Карточканы ашу';

  @override
  String get closeTicket => 'Өтінішті жабу';

  @override
  String closeTicketTitle(String number) {
    return '$number өтінішін жабу керек пе?';
  }

  @override
  String get closeTicketText =>
      'Пайдаланушы «Диалог аяқталды» дегенді көріп, жауапты бағалай алады. Бұл өтінішке енді жазуға болмайды.';

  @override
  String ticketClosedAt(String time) {
    return 'Өтініш $time жабылды';
  }

  @override
  String get agoNow => 'қазір';

  @override
  String agoMinutes(int count) {
    return '$count мин';
  }

  @override
  String agoHours(int count) {
    return '$count сағ';
  }

  @override
  String get ticketDetailsTooltip => 'Өтініш мәліметтері';

  @override
  String get settingsSubtitle => 'Станция тарифтері және әрекеттер журналы';

  @override
  String get settingsTariffs => 'Тарифтер';

  @override
  String get settingsAudit => 'Әрекеттер журналы';

  @override
  String get tariffsTitle => 'Станция тарифтері';

  @override
  String get tariffsText =>
      'Әр станцияның кВт·сағ бағасы. Тұрып қалу ақысы станция формасында өзгертіледі.';

  @override
  String get tariffsEmpty => 'Әзірге станция жоқ';

  @override
  String changePrice(int count) {
    return 'Бағаны өзгерту ($count)';
  }

  @override
  String get colIdleFee => 'Тұрып қалу';

  @override
  String idlePerMinute(String price) {
    return '$price/мин';
  }

  @override
  String get selectAll => 'Барлығын таңдау';

  @override
  String get priceHistory => 'Баға тарихы';

  @override
  String get priceTitle => 'Жаңа баға';

  @override
  String get priceLabel => 'кВт·сағ бағасы, ₸';

  @override
  String get priceHint => 'Мысалы, 19,50';

  @override
  String get priceNote =>
      'Жүріп жатқан зарядтау басталған кездегі бағамен есептеледі. Тұрып қалу ақысы өзгермейді.';

  @override
  String get apply => 'Қолдану';

  @override
  String get priceChanged => 'Баға өзгертілді';

  @override
  String auditAction(String key, String action) {
    String _temp0 = intl.Intl.selectLogic(
      key,
      {
        'station_create': 'Станция қосылды',
        'station_update': 'Станция өзгертілді',
        'station_tariff': 'Баға өзгертілді',
        'station_reset': 'Қайта іске қосу',
        'station_photo_add': 'Фото қосылды',
        'station_photo_remove': 'Фото жойылды',
        'connector_unlock': 'Коннектор босатылды',
        'user_create': 'Пайдаланушы қосылды',
        'user_update': 'Пайдаланушы өзгертілді',
        'user_delete': 'Пайдаланушы жойылды',
        'partner_profile': 'Деректемелер өзгертілді',
        'document_add': 'Құжат қосылды',
        'document_delete': 'Құжат жойылды',
        'opex_add': 'Шығыс қосылды',
        'opex_delete': 'Шығыс жойылды',
        'month_close': 'Ай жабылды',
        'payout_record': 'Төлем жазылды',
        'refund_create': 'Балансқа қайтару',
        'other': '$action',
      },
    );
    return '$_temp0';
  }

  @override
  String auditGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(
      group,
      {
        'station': 'Станциялар',
        'connector': 'Коннекторлар',
        'user': 'Пайдаланушылар',
        'partner': 'Серіктестер',
        'document': 'Құжаттар',
        'opex': 'Шығыстар',
        'month': 'Айды жабу',
        'payout': 'Төлемдер',
        'refund': 'Қайтарулар',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String get colAction => 'Әрекет';

  @override
  String get colWho => 'Кім';

  @override
  String get colWhat => 'Не';

  @override
  String get colChanges => 'Өзгерістер';

  @override
  String get auditAllDays => 'Барлық күндер';

  @override
  String get auditDeleted => 'Жойылған';

  @override
  String get auditEmpty => 'Жазба жоқ';

  @override
  String get auditEmptyText => 'Сүзгілерді өзгертіңіз немесе тазалаңыз';

  @override
  String get auditOnlyThis => 'Тек осыны көрсету';

  @override
  String get clearFilter => 'Сүзгіні тазалау';

  @override
  String get partnerCabinet => 'Серіктес кабинеті';

  @override
  String get cabinetNote =>
      'Серіктес кабинетті осылай көреді: тек өз станциялары, табысы мен төлемдері. Кезең сандары алдын ала, үлес ай жабылғанда есептеледі.';

  @override
  String get backToUser => 'Карточкаға';

  @override
  String cabinetOnline(int count) {
    return '$count желіде';
  }

  @override
  String cabinetShare(String month) {
    return '$month үлесі';
  }

  @override
  String get cabinetNoShare => 'Айлар әлі жабылмаған';

  @override
  String get cabinetStations => 'Серіктес станциялары';

  @override
  String get cabinetNoStations => 'Серіктесте станция жоқ';

  @override
  String get stationChargesTitle => 'Зарядтау сессиялары';

  @override
  String get stationChargesText => 'Әр сессияның зарядтау уақыты мен төлемі';

  @override
  String get colStart => 'Басталуы';

  @override
  String get colEnd => 'Аяқталуы';

  @override
  String get colClient => 'Клиент';

  @override
  String get clientDeleted => 'Аккаунт жойылған';

  @override
  String get exportExcel => 'Excel-ге экспорттау';

  @override
  String get camerasSubtitle => 'Станциялардағы бейнебақылау';

  @override
  String camerasCount(int count) {
    return '$count камера';
  }

  @override
  String get restartCameras => 'Камераларды қайта жүктеу';

  @override
  String get videoConnecting => 'Қосылуда…';

  @override
  String get videoNoSignal => 'Сигнал жоқ';

  @override
  String get videoFailed => 'Қосылу мүмкін болмады';

  @override
  String get videoReconnect => 'Қайта қосу';

  @override
  String get camerasEmptyTitle => 'Камералар әлі қосылмаған';

  @override
  String get camerasEmptyText =>
      'Станцияларға бейнетіркегіштер қосылғанда, олар осында пайда болады';

  @override
  String get allCameras => 'Барлық камералар';

  @override
  String stationCameras(int count) {
    return 'Станция камералары · $count';
  }

  @override
  String get cameraNotFound => 'Камера табылмады';

  @override
  String get openFullScreen => 'Толық экранда ашу';

  @override
  String get refundAction => 'Балансқа қайтару';

  @override
  String get refundTitle => 'Балансқа қайтару';

  @override
  String refundSubtitle(String date, String cost) {
    return 'Зарядтау $date · $cost';
  }

  @override
  String get refundAmount => 'Қайтару сомасы';

  @override
  String refundTooMuch(String amount) {
    return '$amount аспауы керек: қайтаруға осынша қалды';
  }

  @override
  String get refundReason => 'Себебі';

  @override
  String get refundReasonHint => 'Аудит журналында көрінеді';

  @override
  String get refundSubmit => 'Қайтару';

  @override
  String get refundConfirmTitle => 'Ақшаны қайтару керек пе?';

  @override
  String refundConfirmText(String amount) {
    return '$amount клиент балансына түседі және станция түсімін азайтады. Қайтаруды болдырмау мүмкін емес.';
  }

  @override
  String refundDone(String amount) {
    return 'Клиент балансына $amount қайтарылды';
  }

  @override
  String refundedAmount(String amount) {
    return 'қайтарылды $amount';
  }

  @override
  String get errorRefundExceedsCost =>
      'Мұнша қайтару мүмкін емес: бұл зарядтау үшін бір бөлігі қайтарылды. Бетті жаңартыңыз';

  @override
  String get errorSessionNotRefundable =>
      'Бұл зарядтауды қайтару мүмкін емес: ол әлі төленбеген немесе аккаунт жойылған';
}
