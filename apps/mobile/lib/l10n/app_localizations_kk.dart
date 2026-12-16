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
  String get partnerHome => 'Серіктес кабинеті осында болады';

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
  String get limitTitle => 'Зарядтау лимиті';

  @override
  String get unitTenge => '₸';

  @override
  String get unitKwh => 'кВт·сағ';

  @override
  String kwhValue(int n) {
    return '$n кВт·сағ';
  }

  @override
  String limitApprox(String value, String price) {
    return '≈ $value, 1 кВт·сағ үшін $price';
  }

  @override
  String get limitCustomMoney => 'Өз сомаңыз, ₸';

  @override
  String get limitCustomEnergy => 'Өз мәніңіз, кВт·сағ';

  @override
  String get limitMinMoney => 'Кемінде 100 ₸';

  @override
  String get limitMinEnergy => 'Кемінде 1 кВт·сағ';

  @override
  String get limitLowBalance =>
      'Балансда 100 ₸-ден аз. Зарядтауды бастау үшін толтырыңыз.';

  @override
  String get limitOverBalance =>
      'Лимит баланстан көп. Лимитті азайтыңыз немесе балансты толтырыңыз.';

  @override
  String balanceLine(String amount) {
    return 'Баланс: $amount';
  }

  @override
  String get topUpBalance => 'Балансты толтыру';

  @override
  String port(int n) {
    return 'Порт #$n';
  }

  @override
  String get errorInsufficientFunds => 'Қаражат жеткіліксіз';

  @override
  String get insufficientFundsHint =>
      'Осы лимитпен зарядтауды бастау үшін балансты толтырыңыз.';

  @override
  String get errorConnectorBusy => 'Қосқыш бос емес. Басқасын таңдаңыз.';

  @override
  String get errorConnectorUnavailable =>
      'Қосқыш қолжетімсіз. Басқасын таңдаңыз.';

  @override
  String get errorStationOffline =>
      'Станциямен байланыс жоқ. Кейінірек көріңіз.';

  @override
  String get errorValidation => 'Зарядтау лимитін тексеріңіз';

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
  String get gaugeLimit => 'Лимит';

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
  String get summaryStopLowBalance => 'Тоқтатылды: сома бойынша лимит таусылды';

  @override
  String get summaryStopLimit => 'Тоқтатылды: кВт·сағ лимитіне жетті';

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
  String holdLow(String amount) {
    return 'Лимиттен $amount қалды — зарядтау жақында тоқтайды';
  }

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
}
