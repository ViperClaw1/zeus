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
  String get offlineBanner => 'Нет интернета. Данные могут быть устаревшими';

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
  String get privacyPolicy => 'Политика конфиденциальности';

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
  String get pickConnector => 'Выберите коннектор';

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
  String port(int n) {
    return 'Порт #$n';
  }

  @override
  String get errorInsufficientFunds => 'Недостаточно средств';

  @override
  String get insufficientFundsHint => 'Пополните баланс, чтобы начать зарядку.';

  @override
  String get errorSessionActive =>
      'У вас уже идёт зарядка. Откройте её на главной.';

  @override
  String get errorConnectorBusy => 'Разъём уже занят. Выберите другой.';

  @override
  String get errorConnectorUnavailable => 'Разъём недоступен. Выберите другой.';

  @override
  String get errorStationOffline => 'Станция недоступна. Попробуйте позже.';

  @override
  String get errorValidation =>
      'Не удалось начать. Проверьте данные и попробуйте снова.';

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
  String get gaugeSpent => 'Потрачено';

  @override
  String get gaugeWaiting => 'Ждём данные';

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
  String get receiptLater => 'Чек появится в истории зарядок';

  @override
  String get lowBalanceStopped =>
      'Зарядка остановлена: на балансе осталось около 100 ₸. Пополните его, чтобы заряжать дальше.';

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

  @override
  String get errorStorageUnavailable =>
      'Файлы временно недоступны. Попробуйте позже.';

  @override
  String get topupTitle => 'Пополнить баланс';

  @override
  String get topupCurrentBalance => 'Текущий баланс';

  @override
  String get topupAmountHint => 'Введите сумму';

  @override
  String topupAmountRange(String min, String max) {
    return 'Сумма от $min до $max';
  }

  @override
  String get topupChooseMethod => 'Выберите способ оплаты';

  @override
  String get topupAddMethod => 'Добавить способ оплаты';

  @override
  String get topupNoCards =>
      'Сохранённых карт пока нет: оплатите новой картой, и она появится здесь';

  @override
  String topupDone(String amount) {
    return 'Баланс пополнен на $amount';
  }

  @override
  String get topupDeclined => 'Банк отклонил платёж. Попробуйте другую карту.';

  @override
  String get topupPending =>
      'Банк ещё не ответил. Проверьте баланс через пару минут.';

  @override
  String get cardOther => 'Карта';

  @override
  String get errorPaymentsUnavailable =>
      'Оплата картой временно недоступна. Попробуйте позже.';

  @override
  String get errorCardNotFound =>
      'Эта карта больше не сохранена. Выберите другую.';

  @override
  String get partnerTabHome => 'Главная';

  @override
  String get partnerTabStations => 'Станции';

  @override
  String get partnerTabFinance => 'Финансы';

  @override
  String get partnerRole => 'Партнёр';

  @override
  String partnerGreeting(String name) {
    return 'Добрый день, $name';
  }

  @override
  String partnerStations(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n станций',
      few: '$n станции',
      one: '$n станция',
    );
    return '$_temp0';
  }

  @override
  String partnerShareFor(String month) {
    return 'Ваша доля за $month';
  }

  @override
  String get partnerShareLater => 'Доля появится после закрытия первого месяца';

  @override
  String get partnerDetails => 'Подробнее';

  @override
  String get partnerOwed => 'К выплате';

  @override
  String get partnerIncome => 'Доход';

  @override
  String partnerPeriod(String p) {
    String _temp0 = intl.Intl.selectLogic(
      p,
      {
        'day': 'День',
        'week': 'Неделя',
        'month': 'Месяц',
        'year': 'Год',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get partnerKwh => 'кВт·ч';

  @override
  String get partnerSessionsLabel => 'Сессии';

  @override
  String get partnerRevenue => 'Выручка';

  @override
  String get partnerAttention => 'Требуют внимания';

  @override
  String partnerStationLost(String number) {
    return '$number не на связи';
  }

  @override
  String get partnerMyStations => 'Мои станции';

  @override
  String partnerAllCount(int n) {
    return 'Все $n';
  }

  @override
  String get partnerAll => 'Все';

  @override
  String get partnerNoStations => 'Станций пока нет';

  @override
  String get partnerNothingFound => 'Ничего не нашлось';

  @override
  String get partnerSearchHint => 'Номер или адрес';

  @override
  String get partnerAllStations => 'Всего';

  @override
  String get partnerOnline => 'Онлайн';

  @override
  String get partnerOffline => 'Офлайн';

  @override
  String get partnerDisabled => 'Отключена';

  @override
  String get partnerStationCharging => 'Заряжает';

  @override
  String get partnerFaulted => 'Ошибка';

  @override
  String get partnerToday => 'Сегодня';

  @override
  String get partnerYesterday => 'Вчера';

  @override
  String get partnerConnectors => 'Коннекторы';

  @override
  String get partnerNoLink => 'Нет связи';

  @override
  String get partnerNoLinkHint =>
      'Начать новую зарядку нельзя, пока связь не восстановится';

  @override
  String partnerFree(int n) {
    return '$n свободно';
  }

  @override
  String partnerCharging(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n заряжают',
      one: '$n заряжает',
    );
    return '$_temp0';
  }

  @override
  String get partnerChargeTime => 'Заряд';

  @override
  String partnerHours(int n) {
    return '$n ч';
  }

  @override
  String get partnerAverageSession => 'Средняя сессия';

  @override
  String get partnerTariff => 'Тариф';

  @override
  String partnerPricePerKwh(String price) {
    return '$price / кВт·ч';
  }

  @override
  String get partnerRecentSessions => 'Последние сессии';

  @override
  String get partnerNoSessions => 'Зарядок пока нет';

  @override
  String get partnerSessionActive => 'идёт';

  @override
  String get partnerSessionEmpty => 'без зарядки';

  @override
  String partnerPort(int n) {
    return 'порт $n';
  }

  @override
  String get partnerStationStats => 'Статистика станции';

  @override
  String get partnerReset => 'Перезагрузить станцию';

  @override
  String get partnerWriteSupport => 'Написать в поддержку';

  @override
  String partnerResetTitle(String number) {
    return 'Перезагрузить $number?';
  }

  @override
  String get partnerResetText => 'Станция будет недоступна 1–2 минуты.';

  @override
  String partnerResetCharging(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Сейчас идут $n зарядок — они завершатся, клиенты получат чеки.',
      few: 'Сейчас идут $n зарядки — они завершатся, клиенты получат чеки.',
      one: 'Сейчас идёт $n зарядка — она завершится, клиент получит чек.',
    );
    return '$_temp0';
  }

  @override
  String get partnerResetYes => 'Да, перезагрузить';

  @override
  String get partnerResetSureTitle => 'Точно перезагрузить?';

  @override
  String partnerResetSureText(String number) {
    return 'Отменить команду для $number будет нельзя.';
  }

  @override
  String partnerResetSureCharging(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Зарядка $n клиентов прервётся. Отменить команду будет нельзя.',
      one: 'Зарядка $n клиента прервётся. Отменить команду будет нельзя.',
    );
    return '$_temp0';
  }

  @override
  String get partnerResetNow => 'Перезагрузить сейчас';

  @override
  String get partnerResetRunning => 'Отправляем команду…';

  @override
  String get partnerResetWait =>
      'Ждём ответа станции, обычно это до 30 секунд.';

  @override
  String get partnerResetDone => 'Станция перезагружается';

  @override
  String partnerResetDoneText(String number) {
    return '$number приняла команду и вернётся на связь через 1–2 минуты.';
  }

  @override
  String get partnerResetNotDone => 'Не удалось перезагрузить';

  @override
  String get partnerResetRejected =>
      'Станция отказалась выполнить команду. Попробуйте позже или напишите в поддержку.';

  @override
  String get partnerResetFailed => 'Станция не ответила. Попробуйте позже.';

  @override
  String get partnerBackToStation => 'Вернуться к станции';

  @override
  String get partnerStats => 'Статистика';

  @override
  String partnerConsumption(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Потребление по часам',
        'day': 'Потребление по дням',
        'month': 'Потребление по месяцам',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get partnerByConnector => 'По коннекторам';

  @override
  String partnerSessionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n сессий',
      few: '$n сессии',
      one: '$n сессия',
    );
    return '$_temp0';
  }

  @override
  String get partnerLoad => 'Загруженность';

  @override
  String partnerPeak(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Пиковый час',
        'day': 'Пиковый день',
        'month': 'Пиковый месяц',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get partnerQuiet => 'Самое тихое время';

  @override
  String partnerCurrentMonth(String month) {
    return 'За $month, предварительно';
  }

  @override
  String get partnerAccruals => 'Начисления';

  @override
  String partnerMonthHint(String revenue, String opex) {
    return 'Выручка $revenue · расходы $opex';
  }

  @override
  String get partnerShareBase => 'База для доли';

  @override
  String partnerShareRate(String rate) {
    return 'доля $rate';
  }

  @override
  String get partnerPaid => 'Выплачено';

  @override
  String partnerPaidTotal(String amount) {
    return 'Выплачено $amount';
  }

  @override
  String partnerAccruedTotal(String amount) {
    return 'Начислено $amount';
  }

  @override
  String get partnerPayouts => 'Выплаты';

  @override
  String get partnerNoPayouts => 'Выплат пока нет';

  @override
  String partnerPaymentOrder(String number) {
    return 'Платёжное поручение № $number';
  }

  @override
  String get partnerDocuments => 'Документы';

  @override
  String get partnerReport => 'Отчёт Excel';

  @override
  String get partnerReportHint => 'Сессии, расходы и доля за любой период';

  @override
  String get partnerReportAllStations => 'Все станции';

  @override
  String get partnerReportPeriod => 'Период';

  @override
  String get partnerReportTooLong => 'Выберите период не длиннее 366 дней';

  @override
  String get partnerReportContents =>
      'В файле все сессии периода, расходы и доля за закрытые месяцы.';

  @override
  String get partnerReportBuild => 'Сформировать отчёт';

  @override
  String get partnerCompany => 'Компания и реквизиты';

  @override
  String get partnerCompanyHint => 'БИН, счёт для выплат';

  @override
  String get partnerContract => 'Договор и условия';

  @override
  String get partnerContractHint => 'Партнёрский договор';

  @override
  String partnerContractNumber(String number) {
    return 'Партнёрский договор № $number';
  }

  @override
  String get partnerSupportHint => 'Чат с ZEUS';

  @override
  String get partnerLogoutTitle => 'Выйти из аккаунта?';

  @override
  String get partnerLogoutText => 'Чтобы войти снова, понадобится SMS-код.';

  @override
  String partnerLogoutPhone(String phone) {
    return 'Чтобы войти снова, понадобится SMS-код на номер $phone';
  }

  @override
  String get partnerCompanyCard => 'Компания';

  @override
  String get partnerCompanyName => 'Название';

  @override
  String get partnerTaxId => 'БИН / ИНН';

  @override
  String get partnerContact => 'Контактное лицо';

  @override
  String get partnerLoginPhone => 'Телефон для входа';

  @override
  String get partnerBank => 'Банк';

  @override
  String get partnerAccount => 'Счёт';

  @override
  String get partnerSchedule => 'График';

  @override
  String get partnerMonthly => 'Ежемесячно';

  @override
  String get partnerShare => 'Доля партнёра';

  @override
  String get partnerRequisitesTitle => 'Как изменить реквизиты';

  @override
  String get partnerRequisitesHint =>
      'Через поддержку ZEUS — так мы защищаем ваши выплаты';

  @override
  String get partnerContractCard => 'Партнёрский договор';

  @override
  String get partnerContractActive => 'Действует';

  @override
  String get partnerContractOver => 'Истёк';

  @override
  String partnerContractDates(String from, String to) {
    return 'с $from до $to';
  }

  @override
  String partnerContractOpen(String from) {
    return 'с $from, бессрочный';
  }

  @override
  String get partnerTerms => 'Условия';

  @override
  String get partnerMaintenance => 'Обслуживание станций';

  @override
  String get partnerNoDocuments => 'Документов пока нет';

  @override
  String partnerKb(int n) {
    return '$n КБ';
  }

  @override
  String partnerMb(String n) {
    return '$n МБ';
  }

  @override
  String get supportTitle => 'Поддержка 24/7';

  @override
  String get supportOnline => 'На связи • ответим за пару минут';

  @override
  String get supportToday => 'Сегодня';

  @override
  String get supportYesterday => 'Вчера';

  @override
  String get supportTeam => 'Команда ZEUS';

  @override
  String get supportGreeting =>
      'Здравствуйте!\nПоможем с зарядкой, оплатой\nи любым вопросом о ZEUS.';

  @override
  String get supportTopicsTitle => 'С чем нужна помощь?';

  @override
  String get supportTopicsHint => 'Выберите тему или напишите нам';

  @override
  String get supportTopicCharging => 'Не начинается зарядка';

  @override
  String get supportTopicPayment => 'Оплата и возврат';

  @override
  String get supportTopicOther => 'Другой вопрос';

  @override
  String get supportAroundClock => 'Помогаем круглосуточно';

  @override
  String get supportQueueTitle => 'Вы в очереди';

  @override
  String get supportQueueBody =>
      'Специалист скоро подключится.\nОбычно это занимает до 2 минут.';

  @override
  String get supportQueueHint => 'Можно свернуть чат — переписка сохранится';

  @override
  String get supportQueueCancel => 'Отменить ожидание';

  @override
  String get supportTyping => 'Команда ZEUS печатает…';

  @override
  String get supportOfflineTitle => 'Нет подключения к интернету';

  @override
  String get supportOfflineBody => 'Отправим сообщение, когда появится сеть';

  @override
  String get supportSaved => 'Сообщения и черновик сохранены';

  @override
  String get supportNotSent => 'Не отправлено';

  @override
  String get supportSendFailed => 'Не удалось отправить сообщение';

  @override
  String get supportRetry => 'Повторить отправку';

  @override
  String get supportTextSaved => 'Текст сохранён. Попробуйте ещё раз.';

  @override
  String get supportEdited => 'изменено';

  @override
  String get supportDeleted => 'Сообщение удалено';

  @override
  String get supportEdit => 'Изменить';

  @override
  String get supportDelete => 'Удалить';

  @override
  String get supportEditing => 'Редактирование';

  @override
  String get supportDeleteTitle => 'Удалить сообщение?';

  @override
  String get supportDeleteText =>
      'Оно исчезнет у вас и у оператора, в чате останется «Сообщение удалено».';

  @override
  String get supportInputHint => 'Сообщение';

  @override
  String get supportQuickDone => 'Всё получилось';

  @override
  String get supportQuickNotHelped => 'Не помогло';

  @override
  String supportClosed(String time) {
    return 'Диалог завершён • $time';
  }

  @override
  String get supportRateTitle => 'Мы помогли решить вопрос?';

  @override
  String get supportRateHint => 'Оцените работу команды ZEUS';

  @override
  String get supportRateBad => 'Не помогли';

  @override
  String get supportRateGood => 'Отлично';

  @override
  String get supportRateSend => 'Отправить оценку';

  @override
  String get supportRatedTitle => 'Спасибо за оценку!';

  @override
  String get supportRatedBody => 'Ваш отзыв помогает нам стать лучше';

  @override
  String supportRatedValue(int n) {
    return 'Ваша оценка: $n из 5';
  }

  @override
  String get supportNewQuestion => 'Задать новый вопрос';

  @override
  String get supportPhoto => 'Фото';

  @override
  String get supportSend => 'Отправить';
}
