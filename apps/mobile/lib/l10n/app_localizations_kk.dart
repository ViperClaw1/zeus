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
  String get offlineBanner => 'Интернет жоқ. Деректер ескірген болуы мүмкін';

  @override
  String get retry => 'Қайталау';

  @override
  String get next => 'Әрі қарай';

  @override
  String get logout => 'Шығу';

  @override
  String get onboardingSkip => 'Өткізіп жіберу';

  @override
  String get onboardingStart => 'Бастау';

  @override
  String get onboarding1Title => 'Қозғалысқа\nарналған энергия';

  @override
  String get onboarding1Text =>
      'Электромобиліңізге арналған\nзаманауи зарядтау станциялары.';

  @override
  String get onboarding2Title => 'Зарядтау\nәрқашан жақын';

  @override
  String get onboarding2Text =>
      'Қалаларда, трассаларда және негізгі\nлокацияларда мыңдаған ZEUS ENERGY\nзарядтау станциялары.';

  @override
  String get onboarding3Title => 'Бәрі\nбақылауда';

  @override
  String get onboarding3Text =>
      'Зарядты, уақытты және құнды\nнақты уақытта бақылаңыз.';

  @override
  String get onboardingDemoStation => 'Зарядтау станциясы';

  @override
  String get onboardingDemoRoute => '3.2 км · 8 мин';

  @override
  String get onboardingDemoName => 'ZEUS Energy';

  @override
  String get onboardingDemoPlace => 'Европейский СО';

  @override
  String get onboardingDemoDistance => '2.8 км';

  @override
  String get onboardingDemoCost => '50 ₸';

  @override
  String pinLabel(int free, int total, int kw) {
    return '$free/$total • $kw кВт';
  }

  @override
  String minutes(int m) {
    return '$m мин';
  }

  @override
  String get charging => 'Зарядтау';

  @override
  String get power => 'Қуат';

  @override
  String get time => 'Уақыт';

  @override
  String get cost => 'Құны';

  @override
  String get stationFree => 'Бос';

  @override
  String get phoneTitle => 'Телефон нөмірін енгізіңіз';

  @override
  String get phoneSubtitle => 'Біз сізге растау кодын жібереміз';

  @override
  String get termsPrefix => 'Мен ';

  @override
  String get termsLink => 'пайдалану шарттарымен келісемін';

  @override
  String get termsTitle => 'Пайдалану шарттары';

  @override
  String get privacyPolicy => 'Құпиялық саясаты';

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
  String secondsShort(int seconds) {
    return '$seconds сек';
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
  String get errorForbidden => 'Қолжетімділік жоқ';

  @override
  String get profile => 'Профиль';

  @override
  String get topUp => 'Толтыру';

  @override
  String get scanQr => 'QR сканерлеу';

  @override
  String powerKw(int kw) {
    return '$kw кВт';
  }

  @override
  String get nearestStation => 'Ең жақын бос станция';

  @override
  String nearestSubtitle(String number, String distance) {
    return '$number · $distance';
  }

  @override
  String distanceM(int m) {
    return '$m м';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String get myLocation => 'Менің орным';

  @override
  String pinBusy(int total) {
    return '$total/$total • бос емес';
  }

  @override
  String stationsCaption(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'станция',
    );
    return '$_temp0';
  }

  @override
  String get openIn2gis => '2ГИС-те ашу';

  @override
  String get mapUnavailable => 'Карта уақытша қолжетімсіз';

  @override
  String get back => 'Артқа';

  @override
  String get stationAvailable => 'Қолжетімді';

  @override
  String get stationBusy => 'Бос емес';

  @override
  String get stationDown => 'Қолжетімсіз';

  @override
  String get connectorFree => 'Бос';

  @override
  String get connectorBusy => 'Бос емес';

  @override
  String get connectorUnavailable => 'Қолжетімсіз';

  @override
  String get perKwh => '1 кВт·сағ үшін';

  @override
  String get buildRoute => 'Маршрут құру';

  @override
  String get startCharging => 'Зарядтауды бастау';

  @override
  String get pickConnector => 'Коннекторды таңдаңыз';

  @override
  String get stationUnavailable => 'Станция уақытша қолжетімсіз';

  @override
  String get errorNotFound => 'Станция табылмады';

  @override
  String get barrierOpen => 'Шлагбаумды ашу';

  @override
  String get barrierHint =>
      'Шлагбаумды ашып, станцияға өту үшін нөмірге қоңырау шалыңыз.';

  @override
  String get barrierNoPhoneTitle => 'Телефон нөмірі';

  @override
  String get barrierNoPhone => 'Нөмір кейінірек қосылады';

  @override
  String get call => 'Қоңырау шалу';

  @override
  String get cancel => 'Болдырмау';

  @override
  String get scanTitle => 'QR-кодты сканерлеу';

  @override
  String get scanHint =>
      'Камераны зарядтау станциясындағы\nQR-кодқа бағыттаңыз';

  @override
  String get scanFrameHint => 'QR-кодты жақтауға орналастырыңыз';

  @override
  String get torch => 'Шам';

  @override
  String get gallery => 'Галерея';

  @override
  String get scanTrouble => 'Сканерлеу мүмкін болмай ма?';

  @override
  String get done => 'Дайын';

  @override
  String get qrNotZeus => 'Бұл ZEUS станциясының QR-коды емес';

  @override
  String get qrNotFound => 'Фотода QR-код табылмады';

  @override
  String get cameraDenied =>
      'Камераға рұқсат жоқ. QR-кодты сканерлеу үшін баптауларда рұқсат беріңіз.';

  @override
  String get openSettings => 'Баптауларды ашу';

  @override
  String get cameraUnavailable => 'Камера қолжетімсіз';

  @override
  String port(int n) {
    return 'Порт #$n';
  }

  @override
  String get errorInsufficientFunds => 'Қаражат жеткіліксіз';

  @override
  String get insufficientFundsHint =>
      'Зарядтауды бастау үшін балансты толтырыңыз.';

  @override
  String get errorSessionActive =>
      'Сізде зарядтау жүріп жатыр. Оны басты беттен ашыңыз.';

  @override
  String get errorConnectorBusy => 'Қосқыш бос емес. Басқасын таңдаңыз.';

  @override
  String get errorConnectorUnavailable =>
      'Қосқыш қолжетімсіз. Басқасын таңдаңыз.';

  @override
  String get errorStationOffline => 'Станция қолжетімсіз. Кейінірек көріңіз.';

  @override
  String get errorValidation =>
      'Орындалмады. Деректерді тексеріп, қайталап көріңіз.';

  @override
  String energyKwh(String v) {
    return '$v кВт·сағ';
  }

  @override
  String get energyReceived => 'Алынды';

  @override
  String get chargingTime => 'Уақыт';

  @override
  String minutesValue(int n) {
    return '$n мин';
  }

  @override
  String get gaugeBattery => 'Батарея';

  @override
  String get gaugeSpent => 'Жұмсалды';

  @override
  String get gaugeWaiting => 'Деректер күтілуде';

  @override
  String get toHome => 'Басты бетке';

  @override
  String get cancelCharging => 'Болдырмау';

  @override
  String get stopCharging => 'Сессияны аяқтау';

  @override
  String get sessionStarting => 'Станцияға қосылудамыз…';

  @override
  String get sessionCharging => 'Зарядталуда';

  @override
  String get sessionStopping => 'Зарядтауды аяқтаудамыз…';

  @override
  String get sessionCompleted => 'Зарядтау аяқталды';

  @override
  String get sessionCancelled => 'Зарядтау болдырылмады';

  @override
  String get sessionStationOffline =>
      'Станциямен байланыс үзілді, зарядтау тоқтатылды';

  @override
  String get sessionStationReset =>
      'Станция қайта қосылды, зарядтау тоқтатылды';

  @override
  String get sessionNotStarted => 'Станция зарядтауды бастамады';

  @override
  String get roleClient => 'Пайдаланушы';

  @override
  String get myCar => 'Менің көлігім';

  @override
  String get myCarSoon => 'Көлікті қосу кейінірек қолжетімді болады';

  @override
  String get balanceZeus => 'ZEUS балансы';

  @override
  String get ecoSaved => '96 кг CO₂';

  @override
  String get ecoSavedWith => 'ZEUS ENERGY арқылы үнемделді';

  @override
  String get ecoMotto => 'Таза қала. Болашаққа көбірек энергия.';

  @override
  String get support247 => 'Қолдау 24/7';

  @override
  String get supportHint => 'Зарядтаудың кез келген кезеңінде көмектесеміз';

  @override
  String get startChat => 'Чат бастау';

  @override
  String get settings => 'Баптаулар';

  @override
  String get chargingHistory => 'Зарядтау тарихы';

  @override
  String get aboutApp => 'Қосымша туралы';

  @override
  String get appSettings => 'Қосымша баптаулары';

  @override
  String get appLanguage => 'Қосымша тілі';

  @override
  String get languageRu => 'Русский';

  @override
  String get languageKk => 'Қазақша';

  @override
  String get deleteAccount => 'Аккаунтты жою';

  @override
  String get deleteAccountTitle => 'Аккаунтты жою керек пе?';

  @override
  String get deleteAccountMessage =>
      'Аккаунт пен зарядтау тарихы қалпына келтіру мүмкіндігінсіз жойылады.';

  @override
  String get deleteAccountConfirm => 'Жою';

  @override
  String get historyEmpty => 'Әзірге зарядтау жоқ';

  @override
  String get station => 'Станция';

  @override
  String get receipt => 'Чек';

  @override
  String get errorBalanceNotZero =>
      'Балансыңызда ақша бар. Аккаунтты жою үшін қолдау қызметіне хабарласыңыз.';

  @override
  String get summaryMotto => 'Жолыңыз болсын. Жаңа энергияға дейін!';

  @override
  String get summaryEnergy => 'Алынған энергия';

  @override
  String get summaryTime => 'Зарядтау уақыты';

  @override
  String get summaryPayment => 'Төлем';

  @override
  String get summaryWallet => 'Әмиян';

  @override
  String get summaryTotal => 'Барлығы';

  @override
  String get receiptPdf => 'PDF чекті жүктеу';

  @override
  String get receiptPending => 'Чек дайындалуда';

  @override
  String get receiptLater => 'Чек зарядтау тарихында пайда болады';

  @override
  String get lowBalanceStopped =>
      'Зарядтау тоқтатылды: баланста шамамен 100 ₸ қалды. Әрі қарай зарядтау үшін толтырыңыз.';

  @override
  String get openSession => 'Зарядтау экранын ашу';

  @override
  String get wallet => 'Әмиян';

  @override
  String get walletOperations => 'Операциялар';

  @override
  String get walletEmpty => 'Әзірге операциялар жоқ';

  @override
  String get opTopup => 'Толтыру';

  @override
  String get opTopupKaspi => 'Толтыру · Kaspi';

  @override
  String get opTopupCard => 'Картамен толтыру';

  @override
  String get opCharging => 'Зарядтау';

  @override
  String get opRefund => 'Қайтару';

  @override
  String get opAdjustment => 'Түзету';

  @override
  String get errorStorageUnavailable =>
      'Файлдар уақытша қолжетімсіз. Кейінірек қайталаңыз.';

  @override
  String get topupTitle => 'Балансты толтыру';

  @override
  String get topupCurrentBalance => 'Ағымдағы баланс';

  @override
  String get topupAmountHint => 'Соманы енгізіңіз';

  @override
  String topupAmountRange(String min, String max) {
    return 'Сома $min бастап $max дейін';
  }

  @override
  String get topupChooseMethod => 'Төлем тәсілін таңдаңыз';

  @override
  String get topupAddMethod => 'Төлем тәсілін қосу';

  @override
  String get topupNoCards =>
      'Сақталған карталар әзірге жоқ: жаңа картамен төлеңіз, ол осында пайда болады';

  @override
  String topupDone(String amount) {
    return 'Баланс $amount толтырылды';
  }

  @override
  String get topupDeclined =>
      'Банк төлемді қабылдамады. Басқа картаны қолданып көріңіз.';

  @override
  String get topupPending =>
      'Банк әлі жауап бермеді. Балансты бірнеше минуттан кейін тексеріңіз.';

  @override
  String get cardOther => 'Карта';

  @override
  String get errorPaymentsUnavailable =>
      'Картамен төлеу уақытша қолжетімсіз. Кейінірек қайталаңыз.';

  @override
  String get errorCardNotFound =>
      'Бұл карта енді сақталмаған. Басқасын таңдаңыз.';

  @override
  String get partnerTabHome => 'Басты бет';

  @override
  String get partnerTabStations => 'Станциялар';

  @override
  String get partnerTabFinance => 'Қаржы';

  @override
  String get partnerRole => 'Серіктес';

  @override
  String partnerGreeting(String name) {
    return 'Қайырлы күн, $name';
  }

  @override
  String partnerStations(int n) {
    return '$n станция';
  }

  @override
  String partnerShareFor(String month) {
    return '$month айындағы үлесіңіз';
  }

  @override
  String get partnerShareLater => 'Үлес алғашқы ай жабылғаннан кейін көрінеді';

  @override
  String get partnerDetails => 'Толығырақ';

  @override
  String get partnerOwed => 'Төленуге тиіс';

  @override
  String get partnerIncome => 'Табыс';

  @override
  String partnerPeriod(String p) {
    String _temp0 = intl.Intl.selectLogic(
      p,
      {
        'day': 'Күн',
        'week': 'Апта',
        'month': 'Ай',
        'year': 'Жыл',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get partnerKwh => 'кВт·сағ';

  @override
  String get partnerSessionsLabel => 'Сессиялар';

  @override
  String get partnerRevenue => 'Түсім';

  @override
  String get partnerAttention => 'Назар аударыңыз';

  @override
  String partnerStationLost(String number) {
    return '$number байланыста емес';
  }

  @override
  String get partnerMyStations => 'Менің станцияларым';

  @override
  String partnerAllCount(int n) {
    return 'Барлығы $n';
  }

  @override
  String get partnerAll => 'Барлығы';

  @override
  String get partnerNoStations => 'Әзірге станция жоқ';

  @override
  String get partnerNothingFound => 'Ештеңе табылмады';

  @override
  String get partnerSearchHint => 'Нөмірі немесе мекенжайы';

  @override
  String get partnerAllStations => 'Барлығы';

  @override
  String get partnerOnline => 'Онлайн';

  @override
  String get partnerOffline => 'Офлайн';

  @override
  String get partnerDisabled => 'Өшірілген';

  @override
  String get partnerStationCharging => 'Зарядтап жатыр';

  @override
  String get partnerFaulted => 'Қате';

  @override
  String get partnerToday => 'Бүгін';

  @override
  String get partnerYesterday => 'Кеше';

  @override
  String get partnerConnectors => 'Коннекторлар';

  @override
  String get partnerNoLink => 'Байланыс жоқ';

  @override
  String get partnerNoLinkHint =>
      'Байланыс қалпына келгенше жаңа зарядтауды бастау мүмкін емес';

  @override
  String partnerFree(int n) {
    return '$n бос';
  }

  @override
  String partnerCharging(int n) {
    return '$n зарядтап жатыр';
  }

  @override
  String get partnerChargeTime => 'Зарядтау';

  @override
  String partnerHours(int n) {
    return '$n сағ';
  }

  @override
  String get partnerAverageSession => 'Орташа сессия';

  @override
  String get partnerTariff => 'Тариф';

  @override
  String partnerPricePerKwh(String price) {
    return '$price / кВт·сағ';
  }

  @override
  String get partnerRecentSessions => 'Соңғы сессиялар';

  @override
  String get partnerNoSessions => 'Әзірге зарядтау жоқ';

  @override
  String get partnerSessionActive => 'жүріп жатыр';

  @override
  String get partnerSessionEmpty => 'зарядтаусыз';

  @override
  String partnerPort(int n) {
    return 'порт $n';
  }

  @override
  String get partnerStationStats => 'Станция статистикасы';

  @override
  String get partnerReset => 'Станцияны қайта жүктеу';

  @override
  String get partnerWriteSupport => 'Қолдау қызметіне жазу';

  @override
  String partnerResetTitle(String number) {
    return '$number қайта жүктелсін бе?';
  }

  @override
  String get partnerResetText => 'Станция 1–2 минут қолжетімсіз болады.';

  @override
  String partnerResetCharging(int n) {
    return 'Қазір $n зарядтау жүріп жатыр — олар аяқталады, клиенттер чек алады.';
  }

  @override
  String get partnerResetYes => 'Иә, қайта жүктеу';

  @override
  String get partnerResetSureTitle => 'Шынымен қайта жүктелсін бе?';

  @override
  String partnerResetSureText(String number) {
    return '$number үшін пәрменді қайтару мүмкін емес.';
  }

  @override
  String partnerResetSureCharging(int n) {
    return '$n клиенттің зарядтауы үзіледі. Пәрменді қайтару мүмкін емес.';
  }

  @override
  String get partnerResetNow => 'Қазір қайта жүктеу';

  @override
  String get partnerResetRunning => 'Пәрмен жіберілуде…';

  @override
  String get partnerResetWait =>
      'Станцияның жауабын күтудеміз, әдетте 30 секундқа дейін.';

  @override
  String get partnerResetDone => 'Станция қайта жүктелуде';

  @override
  String partnerResetDoneText(String number) {
    return '$number пәрменді қабылдады, 1–2 минуттан кейін байланысқа шығады.';
  }

  @override
  String get partnerResetNotDone => 'Қайта жүктеу мүмкін болмады';

  @override
  String get partnerResetRejected =>
      'Станция пәрменді орындаудан бас тартты. Кейінірек қайталаңыз немесе қолдау қызметіне жазыңыз.';

  @override
  String get partnerResetFailed =>
      'Станция жауап бермеді. Кейінірек қайталаңыз.';

  @override
  String get partnerBackToStation => 'Станцияға оралу';

  @override
  String get partnerStats => 'Статистика';

  @override
  String partnerConsumption(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Сағат бойынша тұтыну',
        'day': 'Күн бойынша тұтыну',
        'month': 'Ай бойынша тұтыну',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get partnerByConnector => 'Коннекторлар бойынша';

  @override
  String partnerSessionsCount(int n) {
    return '$n сессия';
  }

  @override
  String get partnerLoad => 'Жүктеме';

  @override
  String partnerPeak(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Ең жүктелген сағат',
        'day': 'Ең жүктелген күн',
        'month': 'Ең жүктелген ай',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get partnerQuiet => 'Ең тыныш уақыт';

  @override
  String partnerCurrentMonth(String month) {
    return '$month, алдын ала';
  }

  @override
  String get partnerAccruals => 'Есептелген үлес';

  @override
  String partnerMonthHint(String revenue, String opex) {
    return 'Түсім $revenue · шығын $opex';
  }

  @override
  String get partnerShareBase => 'Үлес базасы';

  @override
  String partnerShareRate(String rate) {
    return 'үлес $rate';
  }

  @override
  String get partnerPaid => 'Төленді';

  @override
  String partnerPaidTotal(String amount) {
    return 'Төленді $amount';
  }

  @override
  String partnerAccruedTotal(String amount) {
    return 'Есептелді $amount';
  }

  @override
  String get partnerPayouts => 'Төлемдер';

  @override
  String get partnerNoPayouts => 'Әзірге төлемдер жоқ';

  @override
  String partnerPaymentOrder(String number) {
    return '№ $number төлем тапсырмасы';
  }

  @override
  String get partnerDocuments => 'Құжаттар';

  @override
  String get partnerReport => 'Excel есебі';

  @override
  String get partnerReportHint =>
      'Кез келген кезеңдегі сессиялар, шығындар және үлес';

  @override
  String get partnerReportAllStations => 'Барлық станциялар';

  @override
  String get partnerReportPeriod => 'Кезең';

  @override
  String get partnerReportTooLong => '366 күннен аспайтын кезеңді таңдаңыз';

  @override
  String get partnerReportContents =>
      'Файлда кезеңдегі барлық сессиялар, жабылған айлардың шығындары мен үлесі бар.';

  @override
  String get partnerReportBuild => 'Есепті құру';

  @override
  String get partnerCompany => 'Компания және деректемелер';

  @override
  String get partnerCompanyHint => 'БСН, төлем шоты';

  @override
  String get partnerContract => 'Шарт және талаптар';

  @override
  String get partnerContractHint => 'Серіктестік шарт';

  @override
  String partnerContractNumber(String number) {
    return '№ $number серіктестік шарт';
  }

  @override
  String get partnerSupportHint => 'ZEUS-пен чат';

  @override
  String get partnerLogoutTitle => 'Аккаунттан шығасыз ба?';

  @override
  String get partnerLogoutText => 'Қайта кіру үшін SMS-код қажет болады.';

  @override
  String partnerLogoutPhone(String phone) {
    return 'Қайта кіру үшін $phone нөміріне SMS-код қажет болады';
  }

  @override
  String get partnerCompanyCard => 'Компания';

  @override
  String get partnerCompanyName => 'Атауы';

  @override
  String get partnerTaxId => 'БСН / ЖСН';

  @override
  String get partnerContact => 'Байланыс тұлғасы';

  @override
  String get partnerLoginPhone => 'Кіру телефоны';

  @override
  String get partnerBank => 'Банк';

  @override
  String get partnerAccount => 'Шот';

  @override
  String get partnerSchedule => 'Кесте';

  @override
  String get partnerMonthly => 'Ай сайын';

  @override
  String get partnerShare => 'Серіктес үлесі';

  @override
  String get partnerRequisitesTitle => 'Деректемелерді қалай өзгертуге болады';

  @override
  String get partnerRequisitesHint =>
      'ZEUS қолдау қызметі арқылы — төлемдеріңізді осылай қорғаймыз';

  @override
  String get partnerContractCard => 'Серіктестік шарт';

  @override
  String get partnerContractActive => 'Қолданыста';

  @override
  String get partnerContractOver => 'Мерзімі өтті';

  @override
  String partnerContractDates(String from, String to) {
    return '$from — $to';
  }

  @override
  String partnerContractOpen(String from) {
    return '$from бастап, мерзімсіз';
  }

  @override
  String get partnerTerms => 'Талаптар';

  @override
  String get partnerMaintenance => 'Станцияларға қызмет көрсету';

  @override
  String get partnerNoDocuments => 'Әзірге құжаттар жоқ';

  @override
  String partnerKb(int n) {
    return '$n КБ';
  }

  @override
  String partnerMb(String n) {
    return '$n МБ';
  }

  @override
  String get supportTitle => 'Қолдау 24/7';

  @override
  String get supportOnline => 'Байланыстамыз • бірнеше минутта жауап береміз';

  @override
  String get supportToday => 'Бүгін';

  @override
  String get supportYesterday => 'Кеше';

  @override
  String get supportTeam => 'ZEUS командасы';

  @override
  String get supportGreeting =>
      'Сәлеметсіз бе!\nҚуаттау, төлем және ZEUS туралы\nкез келген сұрақ бойынша көмектесеміз.';

  @override
  String get supportTopicsTitle => 'Қандай көмек керек?';

  @override
  String get supportTopicsHint => 'Тақырыпты таңдаңыз немесе бізге жазыңыз';

  @override
  String get supportTopicCharging => 'Қуаттау басталмайды';

  @override
  String get supportTopicPayment => 'Төлем және қайтару';

  @override
  String get supportTopicOther => 'Басқа сұрақ';

  @override
  String get supportAroundClock => 'Тәулік бойы көмектесеміз';

  @override
  String get supportQueueTitle => 'Сіз кезектесіз';

  @override
  String get supportQueueBody =>
      'Маман жақында қосылады.\nӘдетте бұл 2 минутқа дейін созылады.';

  @override
  String get supportQueueHint => 'Чатты жаба аласыз — хат алмасу сақталады';

  @override
  String get supportQueueCancel => 'Күтуді тоқтату';

  @override
  String get supportTyping => 'ZEUS командасы жазып жатыр…';

  @override
  String get supportOfflineTitle => 'Интернет байланысы жоқ';

  @override
  String get supportOfflineBody => 'Желі пайда болғанда хабарламаны жібереміз';

  @override
  String get supportSaved => 'Хабарламалар мен жоба сақталды';

  @override
  String get supportNotSent => 'Жіберілмеді';

  @override
  String get supportSendFailed => 'Хабарламаны жіберу мүмкін болмады';

  @override
  String get supportRetry => 'Қайта жіберу';

  @override
  String get supportTextSaved => 'Мәтін сақталды. Қайталап көріңіз.';

  @override
  String get supportEdited => 'өзгертілді';

  @override
  String get supportDeleted => 'Хабарлама жойылды';

  @override
  String get supportEdit => 'Өзгерту';

  @override
  String get supportDelete => 'Жою';

  @override
  String get supportEditing => 'Өңдеу';

  @override
  String get supportDeleteTitle => 'Хабарламаны жою керек пе?';

  @override
  String get supportDeleteText =>
      'Ол сізде де, операторда да жойылады, чатта «Хабарлама жойылды» қалады.';

  @override
  String get supportInputHint => 'Хабарлама';

  @override
  String get supportQuickDone => 'Бәрі шықты';

  @override
  String get supportQuickNotHelped => 'Көмектеспеді';

  @override
  String supportClosed(String time) {
    return 'Диалог аяқталды • $time';
  }

  @override
  String get supportRateTitle => 'Сұрағыңызды шешуге көмектестік пе?';

  @override
  String get supportRateHint => 'ZEUS командасының жұмысын бағалаңыз';

  @override
  String get supportRateBad => 'Көмектеспеді';

  @override
  String get supportRateGood => 'Тамаша';

  @override
  String get supportRateSend => 'Бағаны жіберу';

  @override
  String get supportRatedTitle => 'Бағаңызға рахмет!';

  @override
  String get supportRatedBody => 'Пікіріңіз бізге жақсаруға көмектеседі';

  @override
  String supportRatedValue(int n) {
    return 'Сіздің бағаңыз: 5-тен $n';
  }

  @override
  String get supportNewQuestion => 'Жаңа сұрақ қою';

  @override
  String get supportPhoto => 'Фото';

  @override
  String get supportSend => 'Жіберу';
}
