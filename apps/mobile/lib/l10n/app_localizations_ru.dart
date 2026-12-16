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
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get onboarding1Title => 'Энергия\nдля движения';

  @override
  String get onboarding1Text =>
      'Современные зарядные станции\nдля вашего электромобиля.';

  @override
  String get onboarding2Title => 'Зарядка\nвсегда рядом';

  @override
  String get onboarding2Text =>
      'Тысячи зарядных станций ZEUS ENERGY\nв городах, на трассах и в ключевых\nлокациях.';

  @override
  String get onboarding3Title => 'Всё под\nконтролем';

  @override
  String get onboarding3Text =>
      'Следите за зарядом, временем\nи стоимостью в реальном времени.';

  @override
  String get onboardingDemoStation => 'Зарядная станция';

  @override
  String get onboardingDemoRoute => '3.2 км · 8 мин';

  @override
  String get onboardingDemoName => 'ZEUS Energy';

  @override
  String get onboardingDemoPlace => 'ТЦ Европейский';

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
  String get charging => 'Зарядка';

  @override
  String get power => 'Мощность';

  @override
  String get time => 'Время';

  @override
  String get cost => 'Стоимость';

  @override
  String get stationFree => 'Свободна';

  @override
  String get phoneTitle => 'Введите номер телефона';

  @override
  String get phoneSubtitle => 'Мы отправим Вам код для подтверждения';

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
  String secondsShort(int seconds) {
    return '$seconds сек';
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
  String get errorForbidden => 'Нет доступа';

  @override
  String get partnerHome => 'Кабинет партнёра появится здесь';

  @override
  String get profile => 'Профиль';

  @override
  String get topUp => 'Пополнить';

  @override
  String get scanQr => 'Сканировать QR';

  @override
  String powerKw(int kw) {
    return '$kw кВт';
  }

  @override
  String get nearestStation => 'Ближайшая свободная станция';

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
  String get myLocation => 'Моё местоположение';

  @override
  String pinBusy(int total) {
    return '$total/$total • занята';
  }

  @override
  String stationsCaption(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'станций',
      few: 'станции',
      one: 'станция',
    );
    return '$_temp0';
  }

  @override
  String get openIn2gis => 'Открыть в 2ГИС';

  @override
  String get mapUnavailable => 'Карта временно недоступна';

  @override
  String get back => 'Назад';

  @override
  String get stationAvailable => 'Доступна';

  @override
  String get stationBusy => 'Занята';

  @override
  String get stationDown => 'Недоступна';

  @override
  String get connectorFree => 'Свободен';

  @override
  String get connectorBusy => 'Занят';

  @override
  String get connectorUnavailable => 'Недоступен';

  @override
  String get perKwh => 'за 1 кВт·ч';

  @override
  String get buildRoute => 'Построить маршрут';

  @override
  String get startCharging => 'Начать зарядку';

  @override
  String get stationUnavailable => 'Станция временно недоступна';

  @override
  String get errorNotFound => 'Станция не найдена';

  @override
  String get barrierOpen => 'Открыть шлагбаум';

  @override
  String get barrierHint =>
      'Позвоните по номеру, чтобы открыть шлагбаум и проехать к станции.';

  @override
  String get barrierNoPhoneTitle => 'Номер телефона';

  @override
  String get barrierNoPhone => 'Номер будет добавлен позже';

  @override
  String get call => 'Позвонить';

  @override
  String get cancel => 'Отмена';

  @override
  String get scanTitle => 'Сканирование QR-кода';

  @override
  String get scanHint => 'Наведите камеру на QR-код\nна зарядной станции';

  @override
  String get scanFrameHint => 'Поместите QR-код в рамку';

  @override
  String get torch => 'Фонарик';

  @override
  String get gallery => 'Галерея';

  @override
  String get scanTrouble => 'Не получается отсканировать?';

  @override
  String get done => 'Готово';

  @override
  String get qrNotZeus => 'Это не QR-код станции ZEUS';

  @override
  String get qrNotFound => 'На фото не найден QR-код';

  @override
  String get cameraDenied =>
      'Нет доступа к камере. Разрешите его в настройках, чтобы сканировать QR-код.';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get cameraUnavailable => 'Камера недоступна';

  @override
  String get limitTitle => 'Лимит зарядки';

  @override
  String get unitTenge => '₸';

  @override
  String get unitKwh => 'кВт·ч';

  @override
  String kwhValue(int n) {
    return '$n кВт·ч';
  }

  @override
  String limitApprox(String value, String price) {
    return '≈ $value по $price за 1 кВт·ч';
  }

  @override
  String get limitCustomMoney => 'Своя сумма, ₸';

  @override
  String get limitCustomEnergy => 'Своё значение, кВт·ч';

  @override
  String get limitMinMoney => 'Минимум 100 ₸';

  @override
  String get limitMinEnergy => 'Минимум 1 кВт·ч';

  @override
  String get limitLowBalance =>
      'На балансе меньше 100 ₸. Пополните его, чтобы начать зарядку.';

  @override
  String get limitOverBalance =>
      'Лимит больше баланса. Уменьшите лимит или пополните баланс.';

  @override
  String balanceLine(String amount) {
    return 'Баланс: $amount';
  }

  @override
  String get topUpBalance => 'Пополнить баланс';

  @override
  String port(int n) {
    return 'Порт #$n';
  }

  @override
  String get errorInsufficientFunds => 'Недостаточно средств';

  @override
  String get insufficientFundsHint =>
      'Пополните баланс, чтобы начать зарядку с этим лимитом.';

  @override
  String get errorConnectorBusy => 'Разъём уже занят. Выберите другой.';

  @override
  String get errorConnectorUnavailable => 'Разъём недоступен. Выберите другой.';

  @override
  String get errorStationOffline => 'Станция не на связи. Попробуйте позже.';

  @override
  String get errorValidation => 'Проверьте лимит зарядки';

  @override
  String energyKwh(String v) {
    return '$v кВт·ч';
  }

  @override
  String get energyReceived => 'Получено';

  @override
  String get chargingTime => 'Время';

  @override
  String minutesValue(int n) {
    return '$n мин';
  }

  @override
  String get gaugeBattery => 'Батарея';

  @override
  String get gaugeLimit => 'Лимит';

  @override
  String get toHome => 'На главную';

  @override
  String get cancelCharging => 'Отменить';

  @override
  String get stopCharging => 'Завершить сессию';

  @override
  String get sessionStarting => 'Подключаемся к станции…';

  @override
  String get sessionCharging => 'Зарядка идёт';

  @override
  String get sessionStopping => 'Завершаем зарядку…';

  @override
  String get sessionCompleted => 'Зарядка завершена';

  @override
  String get sessionCancelled => 'Зарядка отменена';

  @override
  String get sessionStationOffline =>
      'Станция потеряла связь, зарядка остановлена';

  @override
  String get sessionStationReset =>
      'Станция перезагрузилась, зарядка остановлена';

  @override
  String get sessionNotStarted => 'Станция не начала зарядку';

  @override
  String get roleClient => 'Пользователь';

  @override
  String get myCar => 'Мой автомобиль';

  @override
  String get myCarSoon => 'Добавление автомобиля появится позже';

  @override
  String get balanceZeus => 'Баланс ZEUS';

  @override
  String get ecoSaved => '96 кг CO₂';

  @override
  String get ecoSavedWith => 'сэкономлено с ZEUS ENERGY';

  @override
  String get ecoMotto => 'Чище город. Больше энергии для будущего.';

  @override
  String get support247 => 'Поддержка 24/7';

  @override
  String get supportHint => 'Поможем на любом этапе зарядки';

  @override
  String get startChat => 'Начать чат';

  @override
  String get settings => 'Настройки';

  @override
  String get chargingHistory => 'История зарядок';

  @override
  String get aboutApp => 'О приложении';

  @override
  String get appSettings => 'Настройки приложения';

  @override
  String get appLanguage => 'Язык приложения';

  @override
  String get languageRu => 'Русский';

  @override
  String get languageKk => 'Қазақша';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountMessage =>
      'Аккаунт и история зарядок будут удалены без возможности восстановления.';

  @override
  String get deleteAccountConfirm => 'Удалить';

  @override
  String get historyEmpty => 'Зарядок пока нет';

  @override
  String get station => 'Станция';

  @override
  String get receipt => 'Чек';

  @override
  String get errorBalanceNotZero =>
      'На балансе есть деньги. Чтобы удалить аккаунт, обратитесь в поддержку.';

  @override
  String get summaryMotto => 'Хорошей дороги. До новой энергии!';

  @override
  String get summaryStopLowBalance => 'Остановлена: исчерпан лимит по сумме';

  @override
  String get summaryStopLimit => 'Остановлена: достигнут лимит кВт·ч';

  @override
  String get summaryEnergy => 'Получено энергии';

  @override
  String get summaryTime => 'Время зарядки';

  @override
  String get summaryPayment => 'Оплата';

  @override
  String get summaryWallet => 'Кошелёк';

  @override
  String get summaryTotal => 'Итого';

  @override
  String get receiptPdf => 'Скачать чек PDF';

  @override
  String get receiptPending => 'Чек формируется';

  @override
  String holdLow(String amount) {
    return 'Осталось $amount из лимита — скоро зарядка остановится';
  }

  @override
  String get openSession => 'Открыть экран зарядки';

  @override
  String get wallet => 'Кошелёк';

  @override
  String get walletOperations => 'Операции';

  @override
  String get walletEmpty => 'Операций пока нет';

  @override
  String get opTopup => 'Пополнение';

  @override
  String get opTopupKaspi => 'Пополнение · Kaspi';

  @override
  String get opTopupCard => 'Пополнение картой';

  @override
  String get opCharging => 'Зарядка';

  @override
  String get opRefund => 'Возврат';

  @override
  String get opAdjustment => 'Корректировка';
}
