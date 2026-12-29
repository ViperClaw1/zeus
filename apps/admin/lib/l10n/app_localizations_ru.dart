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
  String get roleAccountant => 'Бухгалтер';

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
  String get toFinance => 'К финансам';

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

  @override
  String stationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станций',
      few: '$count станции',
      one: '$count станция',
    );
    return '$_temp0';
  }

  @override
  String get searchStations => 'Поиск: номер, название, адрес';

  @override
  String get kpiTotal => 'Станций всего';

  @override
  String get kpiActive => 'Активные сейчас';

  @override
  String kpiCharging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заряжают',
      one: '$count заряжает',
    );
    return '$_temp0';
  }

  @override
  String get kpiFaulty => 'Неисправные';

  @override
  String get kpiAttention => 'Ошибка или нет связи';

  @override
  String get allStations => 'Все станции';

  @override
  String get tabAll => 'Все';

  @override
  String get stateOnline => 'Онлайн';

  @override
  String get stateCharging => 'Заряжает';

  @override
  String get tabCharging => 'Заряжают';

  @override
  String get stateOffline => 'Офлайн';

  @override
  String get stateError => 'Ошибка';

  @override
  String get stateDisabled => 'Выключена';

  @override
  String get tabDisabled => 'Выключены';

  @override
  String get colStation => 'Станция';

  @override
  String get colStatus => 'Статус';

  @override
  String get colConnectors => 'Свободно / всего';

  @override
  String get colPower => 'Мощность';

  @override
  String get colTariff => 'Тариф';

  @override
  String get colOwner => 'Владелец';

  @override
  String get colEnabled => 'Вкл';

  @override
  String get colActions => 'Действия';

  @override
  String get disabledHint =>
      'Выключенная станция не принимает зарядки. В приложении клиента она показывается серым пином с плашкой «Недоступна».';

  @override
  String powerKw(int power) {
    return '$power кВт';
  }

  @override
  String tariffPerKwh(String price) {
    return '$price/кВт·ч';
  }

  @override
  String get ownerPartner => 'Партнёр';

  @override
  String shownOf(int shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total станций',
      one: '$total станции',
    );
    return 'Показано $shown из $_temp0';
  }

  @override
  String get prevPage => 'Предыдущая страница';

  @override
  String get nextPage => 'Следующая страница';

  @override
  String get reset => 'Перезагрузить';

  @override
  String resetTitle(String number) {
    return 'Перезагрузить $number?';
  }

  @override
  String get resetText => 'Станция будет недоступна 1–2 минуты.';

  @override
  String resetCharging(int count, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Сейчас идут $count зарядок ($details) — они будут завершены, клиенты получат чеки.',
      few:
          'Сейчас идут $count зарядки ($details) — они будут завершены, клиенты получат чеки.',
      one:
          'Сейчас идёт $count зарядка ($details) — она будет завершена, клиент получит чек.',
    );
    return '$_temp0';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String chargeOnConnector(int number, int minutes) {
    return 'коннектор $number, $minutes мин';
  }

  @override
  String chargeMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String resetAccepted(String number) {
    return '$number перезагружается';
  }

  @override
  String resetRejected(String number, String reason) {
    return '$number: станция отказала ($reason)';
  }

  @override
  String resetFailed(String number) {
    return '$number: станция не ответила, попробуйте позже';
  }

  @override
  String get errorStationOffline => 'Станция не на связи';

  @override
  String get nothingFound => 'Станции не найдены';

  @override
  String get nothingFoundText => 'Измените запрос, фильтры или вкладку.';

  @override
  String get retry => 'Повторить';

  @override
  String get filters => 'Фильтры';

  @override
  String get resetAll => 'Сбросить всё';

  @override
  String get resetFilters => 'Сбросить';

  @override
  String get close => 'Закрыть';

  @override
  String get filterOwner => 'Владелец';

  @override
  String get ownerPartners => 'Партнёры';

  @override
  String get filterType => 'Тип разъёма';

  @override
  String get filterMore => 'Дополнительно';

  @override
  String get filterBarrier => 'Есть шлагбаум';

  @override
  String get filterBarrierHint => 'Въезд по звонку';

  @override
  String get filterIdleFee => 'Включена плата за простой';

  @override
  String get filterShowDisabled => 'Показывать выключенные';

  @override
  String get allPartners => 'Все партнёры';

  @override
  String partnerStations(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станций',
      few: '$count станции',
      one: '$count станция',
    );
    return '$name · $_temp0';
  }

  @override
  String showStations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count станций',
      few: 'Показать $count станции',
      one: 'Показать $count станцию',
      zero: 'Нет станций',
    );
    return '$_temp0';
  }

  @override
  String get quickView => 'Быстрый просмотр';

  @override
  String get connectorsTitle => 'Коннекторы';

  @override
  String get infoTitle => 'Информация';

  @override
  String chargingOf(int charging, int total) {
    return 'Заряжает · $charging из $total';
  }

  @override
  String get linkOk => 'На связи';

  @override
  String get connAvailable => 'Свободен';

  @override
  String get connOccupied => 'Занят';

  @override
  String get connCharging => 'Заряжает';

  @override
  String get connFaulted => 'Ошибка';

  @override
  String get connUnavailable => 'Недоступен';

  @override
  String get connOffline => 'Нет связи';

  @override
  String offlineTitle(String number) {
    return '$number не на связи';
  }

  @override
  String get offlineText => 'Статусы коннекторов могут быть неактуальны.';

  @override
  String get financeSubtitle => 'Общий доход, потребление и доход по станциям';

  @override
  String periodName(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'День',
        'week': 'Неделя',
        'month': 'Месяц',
        'other': 'Год',
      },
    );
    return '$_temp0';
  }

  @override
  String get pickDate => 'Выбрать дату';

  @override
  String trendToPrevious(String percent, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'к предыдущему дню',
        'week': 'к прошлой неделе',
        'month': 'к прошлому месяцу',
        'other': 'к прошлому году',
      },
    );
    return '$percent% $_temp0';
  }

  @override
  String kpiRevenue(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'Общий доход за день',
        'week': 'Общий доход за неделю',
        'month': 'Общий доход за месяц',
        'other': 'Общий доход за год',
      },
    );
    return '$_temp0';
  }

  @override
  String get kpiToday => 'Доход сегодня';

  @override
  String get kpiEnergy => 'Продано энергии';

  @override
  String get kpiSessions => 'Зарядок';

  @override
  String averageCheck(String amount) {
    return 'Ср. чек $amount';
  }

  @override
  String energyKwh(String value) {
    return '$value кВт·ч';
  }

  @override
  String get revenueTitle => 'Общий доход';

  @override
  String byUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'По часам',
        'day': 'По дням',
        'other': 'По месяцам',
      },
    );
    return '$_temp0';
  }

  @override
  String averageRevenue(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Среднее в час',
        'day': 'Среднее в день',
        'other': 'Среднее в месяц',
      },
    );
    return '$_temp0';
  }

  @override
  String bestBucket(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Лучший час',
        'day': 'Лучший день',
        'other': 'Лучший месяц',
      },
    );
    return '$_temp0';
  }

  @override
  String averageShort(String value) {
    return 'Ср. $value';
  }

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зарядок',
      few: '$count зарядки',
      one: '$count зарядка',
    );
    return '$_temp0';
  }

  @override
  String get noRevenue => 'За этот период дохода нет';

  @override
  String get incomeTitle => 'Доход по станциям';

  @override
  String get topStations => 'Топ-5';

  @override
  String get colEnergy => 'Потребление';

  @override
  String get colIncome => 'Доход';

  @override
  String get colShare => 'Доля в доходе';

  @override
  String get incomeHint =>
      'Нажмите на станцию: расходы, доля партнёра, закрытие месяца';

  @override
  String get prevMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get monthOpen => 'Предварительно';

  @override
  String monthClosedAt(String date) {
    return 'Закрыт $date';
  }

  @override
  String get monthRevenue => 'Выручка за месяц';

  @override
  String get opexTitle => 'Расходы на станцию';

  @override
  String get opexEmpty => 'Расходов за месяц ещё нет';

  @override
  String get opexTotal => 'Итого расходов';

  @override
  String get opexItem => 'Статья, например реклама';

  @override
  String get opexAmount => 'Сумма, ₸';

  @override
  String get opexAmountInvalid =>
      'Сумма больше нуля, не больше двух знаков после запятой';

  @override
  String get opexAdd => 'Добавить';

  @override
  String get opexDelete => 'Удалить статью';

  @override
  String get opexDeleteTitle => 'Удалить статью расходов?';

  @override
  String get delete => 'Удалить';

  @override
  String get partnerShare => 'Доля партнёра';

  @override
  String get shareBase => 'Выручка минус расходы';

  @override
  String get partnerRate => 'Ставка партнёра';

  @override
  String get shareToAccrue => 'К начислению';

  @override
  String get shareAccrued => 'Начислено';

  @override
  String get closeMonth => 'Закрыть месяц';

  @override
  String closeMonthTitle(String month) {
    return 'Закрыть месяц: $month?';
  }

  @override
  String closeMonthText(String station, String share) {
    return '$station: партнёру будет начислено $share. Отменить закрытие нельзя, расходы за этот месяц больше не изменить.';
  }

  @override
  String get closeBlockZeus =>
      'Станция ZEUS: доли партнёра нет, закрывать месяц не нужно';

  @override
  String get closeBlockRunning => 'Закрыть можно после окончания месяца';

  @override
  String get closeBlockNoOpex =>
      'Внесите расходы: без них месяц не закрывается';

  @override
  String get errorMonthClosed => 'Месяц уже закрыт, расходы не изменить';

  @override
  String get partnersTitle => 'Выплаты партнёрам';

  @override
  String get partnersHint =>
      'Долг на сегодня. Нажмите на партнёра: реквизиты, запись выплаты, история';

  @override
  String get partnersEmpty => 'Партнёрских станций пока нет';

  @override
  String stationsOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count станций',
      few: '$count станции',
      one: '$count станция',
    );
    return '$_temp0';
  }

  @override
  String lastPayout(String date) {
    return 'Последняя: $date';
  }

  @override
  String get owed => 'К выплате';

  @override
  String owedAmount(String amount) {
    return 'К выплате $amount';
  }

  @override
  String get nothingOwed =>
      'Долга нет. Он появится после закрытия месяца станции';

  @override
  String get requisites => 'Реквизиты';

  @override
  String get requisitesEmpty =>
      'Реквизиты не заполнены, их вносит администратор';

  @override
  String get requisitesFailed => 'Не удалось загрузить реквизиты';

  @override
  String get reqCompany => 'Получатель';

  @override
  String get reqTaxId => 'БИН / ИНН';

  @override
  String get reqBank => 'Банк';

  @override
  String get reqAccount => 'Счёт';

  @override
  String get reqContract => 'Договор';

  @override
  String get newPayout => 'Новая выплата';

  @override
  String get payoutReference => '№ платёжного поручения';

  @override
  String paidOn(String date) {
    return 'Переведено $date';
  }

  @override
  String get recordPayout => 'Записать выплату';

  @override
  String get recordPayoutTitle => 'Записать выплату?';

  @override
  String recordPayoutText(
    String partner,
    String amount,
    String reference,
    String date,
  ) {
    return '$partner: $amount, поручение № $reference от $date. Запись нельзя изменить или удалить. Деньги ZEUS не переводит, перевод уже должен быть сделан в банке.';
  }

  @override
  String get payoutsHistory => 'История выплат';

  @override
  String get payoutsEmpty => 'Выплат ещё не было';

  @override
  String payoutLine(String date, String reference) {
    return '$date · № $reference';
  }

  @override
  String get errorPayoutExceedsOwed => 'Сумма больше долга перед партнёром';

  @override
  String get errorPayoutDuplicate => 'Поручение с этим номером уже внесено';

  @override
  String get roleClient => 'Клиент';

  @override
  String get roleAdminText => 'Полный доступ';

  @override
  String get rolePartnerText => 'Свои станции и финансы';

  @override
  String get roleClientText => 'Зарядка и баланс';

  @override
  String get roleAccountantText => 'Финансы и выплаты';

  @override
  String get usersSubtitle => 'Админы, партнёры и клиенты';

  @override
  String get searchUsers => 'Имя или телефон';

  @override
  String get tabAdmins => 'Админы';

  @override
  String get tabAccountants => 'Бухгалтеры';

  @override
  String get tabClients => 'Клиенты';

  @override
  String get addUser => 'Добавить пользователя';

  @override
  String get kpiUsers => 'Всего пользователей';

  @override
  String get kpiBalances => 'Балансы клиентов';

  @override
  String kpiAverage(String amount) {
    return 'Ср. $amount';
  }

  @override
  String get allUsers => 'Все пользователи';

  @override
  String get colUser => 'Пользователь';

  @override
  String get colRole => 'Роль';

  @override
  String get colPhone => 'Телефон';

  @override
  String get colBalance => 'Баланс';

  @override
  String get colCharges => 'Зарядок';

  @override
  String get colRegistered => 'Регистрация';

  @override
  String get userActive => 'Активен';

  @override
  String get userBlocked => 'Заблокирован';

  @override
  String get usersNotFound => 'Пользователи не найдены';

  @override
  String get usersNotFoundText => 'Измените запрос или вкладку.';

  @override
  String usersShown(int shown, int total) {
    return 'Показано $shown из $total';
  }

  @override
  String get edit => 'Редактировать';

  @override
  String get save => 'Сохранить';

  @override
  String get newUser => 'Новый пользователь';

  @override
  String get newUserHint =>
      'Выберите роль и заполните данные. Роль потом не изменить';

  @override
  String get userName => 'ФИО или компания';

  @override
  String get userNameHint => 'Можно заполнить позже';

  @override
  String get userPhone => 'Телефон для входа';

  @override
  String get userPhoneInvalid =>
      'Номер Казахстана (+7) или Кыргызстана (+996) целиком';

  @override
  String addRole(String role) {
    String _temp0 = intl.Intl.selectLogic(
      role,
      {
        'admin': 'Добавить администратора',
        'partner': 'Добавить партнёра',
        'accountant': 'Добавить бухгалтера',
        'other': 'Добавить клиента',
      },
    );
    return '$_temp0';
  }

  @override
  String get editUser => 'Данные пользователя';

  @override
  String get userBlockedText =>
      'Войти нельзя, открытый вход закроется в течение 15 минут. Идущая зарядка не остановится';

  @override
  String deleteUserTitle(String name) {
    return 'Удалить: $name?';
  }

  @override
  String deleteUserText(String role) {
    String _temp0 = intl.Intl.selectLogic(
      role,
      {
        'client':
            'Аккаунт удалится без возможности восстановления. Его зарядки останутся в истории станций.',
        'other': 'Аккаунт удалится без возможности восстановления.',
      },
    );
    return '$_temp0';
  }

  @override
  String get errorUserExists => 'С этим номером уже есть аккаунт с такой ролью';

  @override
  String get errorBalanceNotZero => 'Удалить нельзя: на счёте есть деньги';

  @override
  String get errorPartnerHasHistory =>
      'Удалить нельзя: у партнёра есть станции, начисления или выплаты. Его можно заблокировать';

  @override
  String get errorCannotChangeSelf =>
      'Свой аккаунт нельзя заблокировать или удалить';

  @override
  String get backToUsers => 'К пользователям';

  @override
  String get userNotFound => 'Пользователь не найден. Возможно, его удалили';

  @override
  String get block => 'Заблокировать';

  @override
  String get unblock => 'Разблокировать';

  @override
  String blockUserTitle(String name) {
    return 'Заблокировать: $name?';
  }

  @override
  String get kpiConsumed => 'Потреблено';

  @override
  String get kpiSpent => 'Потрачено';

  @override
  String get kpiAverageCharge => 'Средняя сессия';

  @override
  String get chargingNow => 'Заряжается сейчас';

  @override
  String connectorNumber(int number) {
    return 'коннектор $number';
  }

  @override
  String chargeSince(String time) {
    return 'С $time';
  }

  @override
  String batteryPercent(int percent) {
    return 'батарея $percent%';
  }

  @override
  String get chargesTitle => 'История зарядок';

  @override
  String get chargesEmpty => 'Зарядок ещё не было';

  @override
  String get showMore => 'Показать ещё';

  @override
  String get colDate => 'Дата';

  @override
  String get colConnector => 'Коннектор';

  @override
  String get colTime => 'Время';

  @override
  String get colAmount => 'Сумма';

  @override
  String get chargeActive => 'Идёт';

  @override
  String get chargeCompleted => 'Завершена';

  @override
  String get chargeInterrupted => 'Прервана';

  @override
  String get fill => 'Заполнить';

  @override
  String get partnerReqEmpty =>
      'Реквизиты не заполнены: бухгалтеру некуда перевести выплату, а партнёр не видит условия договора';

  @override
  String get partnerReqTitle => 'Реквизиты партнёра';

  @override
  String get partnerReqHint =>
      'Партнёр увидит их в приложении. Изменение пишется в журнал аудита';

  @override
  String get reqContact => 'Контактное лицо';

  @override
  String get reqEmail => 'Email';

  @override
  String get reqContractNumber => 'Номер договора';

  @override
  String get contractFrom => 'Начало договора';

  @override
  String get contractTo => 'Окончание договора';

  @override
  String get contractOpenEnded => 'Бессрочный';

  @override
  String get makeOpenEnded => 'Сделать бессрочным';

  @override
  String get taxIdInvalid => '12 цифр (БИН) или 14 цифр (ИНН)';

  @override
  String get emailInvalid => 'Проверьте адрес';

  @override
  String get accountInvalid => 'От 8 до 34 латинских букв и цифр';

  @override
  String get contractToInvalid => 'Раньше начала договора';

  @override
  String get documentsTitle => 'Документы';

  @override
  String get documentsEmpty =>
      'Документов ещё нет. Загрузите договор в PDF, до 10 МБ';

  @override
  String get uploadPdf => 'Загрузить PDF';

  @override
  String get newDocument => 'Новый документ';

  @override
  String get documentName => 'Название';

  @override
  String get upload => 'Загрузить';

  @override
  String documentSize(String size) {
    return '$size МБ';
  }

  @override
  String get deleteDocumentTitle => 'Удалить документ?';

  @override
  String deleteDocumentText(String title) {
    return '«$title» пропадёт у партнёра в приложении. Восстановить файл нельзя.';
  }

  @override
  String get errorUnsupportedDocument => 'Нужен файл PDF';

  @override
  String get errorPayloadTooLarge => 'Файл слишком большой';

  @override
  String get errorStorageUnavailable =>
      'Хранилище файлов недоступно. Попробуйте позже';

  @override
  String get backToStations => 'К станциям';

  @override
  String get openStation => 'Открыть станцию';

  @override
  String get addStation => 'Добавить станцию';

  @override
  String get stationNotFound => 'Станция не найдена. Возможно, её удалили';

  @override
  String get stationOn => 'Станция включена';

  @override
  String get stationOff => 'Станция выключена';

  @override
  String get kpiPower => 'Мощность';

  @override
  String get kpiChargeTime => 'Время заряда';

  @override
  String kpiAverageSession(int minutes) {
    return 'Ср. сессия $minutes мин';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get kpiCompleted => 'Завершено зарядок';

  @override
  String kpiInterrupted(int count) {
    return '$count прервано';
  }

  @override
  String get consumptionTitle => 'Количество потребления';

  @override
  String peakBucket(String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'hour': 'Пиковый час',
        'day': 'Пиковый день',
        'other': 'Пиковый месяц',
      },
    );
    return '$_temp0';
  }

  @override
  String get noEnergy => 'За этот период зарядок не было';

  @override
  String get unlockConnector => 'Разблокировать';

  @override
  String unlockTitle(int number) {
    return 'Разблокировать коннектор $number?';
  }

  @override
  String unlockText(String number) {
    return '$number отпустит кабель. Используйте, если клиент не может его вынуть.';
  }

  @override
  String get unlockCharging => 'Сейчас на нём идёт зарядка — она остановится.';

  @override
  String unlockAccepted(String number) {
    return '$number: коннектор разблокирован';
  }

  @override
  String get stationInfoTitle => 'Информация о станции';

  @override
  String get stationNo => 'Номер станции';

  @override
  String get stationName => 'Название';

  @override
  String get stationAddress => 'Адрес';

  @override
  String get stationOcppId => 'OCPP ID';

  @override
  String get stationBarrier => 'Шлагбаум';

  @override
  String get barrierNone => 'Нет';

  @override
  String get barrierNoNumber => 'Есть, номера пока нет';

  @override
  String get stationIdleFee => 'Плата за простой';

  @override
  String perMinute(String price) {
    return '$price/мин';
  }

  @override
  String get photosTitle => 'Фото';

  @override
  String get photosEmpty =>
      'Фото ещё нет. JPEG, PNG или WebP до 5 МБ, не больше 10';

  @override
  String get photoFailed => 'Не удалось загрузить фото';

  @override
  String get deletePhotoTitle => 'Удалить фото?';

  @override
  String get deletePhotoText =>
      'Клиенты перестанут видеть его в карточке станции. Восстановить файл нельзя.';

  @override
  String get newStation => 'Новая станция';

  @override
  String stationStep(int step, String title) {
    return 'Шаг $step из 3 · $title';
  }

  @override
  String get stepBasic => 'Основное';

  @override
  String get stepConnection => 'Подключение';

  @override
  String nextStep(String title) {
    return 'Далее · $title';
  }

  @override
  String get createStation => 'Создать станцию';

  @override
  String get stationNoInvalid => 'Целое число от 1';

  @override
  String get stationNameHint => 'Например, Манаса';

  @override
  String get stationAddressHint => 'Город, улица, дом';

  @override
  String get stationPoint => 'Координаты';

  @override
  String get stationPointInvalid =>
      'Широта и долгота через запятую: 43.2380, 76.9450';

  @override
  String get rateInvalid => 'От 0 до 100, не больше двух знаков после запятой';

  @override
  String get partnersFailed => 'Не удалось загрузить партнёров';

  @override
  String get stationActiveText =>
      'Выключенная остаётся на карте, но новые зарядки не принимает';

  @override
  String get addConnector => 'Добавить коннектор';

  @override
  String connectorNo(int number) {
    return '№ $number';
  }

  @override
  String get connectorType => 'Тип';

  @override
  String get connectorCurrent => 'Ток';

  @override
  String get connectorPower => 'Мощность, кВт';

  @override
  String get powerInvalid => 'Больше 0, до 1000';

  @override
  String get connectorsHint =>
      'Номер — это номер разъёма внутри станции (OCPP connectorId)';

  @override
  String get pricePerKwhLabel => 'Тариф, ₸ за кВт·ч';

  @override
  String get idleFeeLabel => 'Простой, ₸ в минуту';

  @override
  String get idleFeeHint =>
      'Пока только сохраняется: за простой деньги не списываются';

  @override
  String get optional => 'Необязательно';

  @override
  String get ocppIdHint =>
      'Должен совпадать с chargeBoxId в настройках станции';

  @override
  String get ocppIdInvalid =>
      'До 48 знаков: латиница, цифры, точка, дефис, подчёркивание';

  @override
  String get barrierPhonesLabel => 'Телефоны шлагбаума';

  @override
  String get barrierPhonesInvalid => 'До 5 номеров +7 через запятую';

  @override
  String get barrierPhonesHint => 'Через запятую. Номер можно добавить позже';

  @override
  String get errorStationExists =>
      'Станция с таким номером или OCPP ID уже есть';

  @override
  String get errorConnectorInUse =>
      'Коннектор нельзя убрать: на нём уже были зарядки';

  @override
  String get errorUnsupportedPhoto => 'Нужно фото JPEG, PNG или WebP';

  @override
  String get menu => 'Меню';

  @override
  String get supportSubtitle => 'Обращения клиентов и партнёров · 24/7';

  @override
  String get supportOpen => 'Открытые';

  @override
  String get supportClosed => 'Закрытые';

  @override
  String get kpiSupportOpen => 'Открытых обращений';

  @override
  String get kpiSupportClosed => 'Закрыто обращений';

  @override
  String get kpiSupportRating => 'Оценка поддержки';

  @override
  String kpiSupportRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По $count отзывам',
      one: 'По $count отзыву',
    );
    return '$_temp0';
  }

  @override
  String get kpiSupportNoRating => 'Оценок пока нет';

  @override
  String get searchTickets => 'Поиск по телефону или имени';

  @override
  String get topicCharging => 'Зарядка';

  @override
  String get topicPayment => 'Оплата';

  @override
  String get topicOther => 'Другое';

  @override
  String get ticketOpen => 'Открыто';

  @override
  String get ticketClosed => 'Закрыто';

  @override
  String get ticketNoText => 'Без текста — только фото';

  @override
  String get ticketsEmpty => 'Обращений нет';

  @override
  String get ticketsEmptyText => 'Новые появятся здесь сами';

  @override
  String get chatPick => 'Выберите обращение';

  @override
  String get chatPickText =>
      'Ответ придёт пользователю в приложение и push-уведомлением';

  @override
  String get replyHint => 'Напишите ответ…';

  @override
  String get attachPhoto => 'Прикрепить фото';

  @override
  String get send => 'Отправить';

  @override
  String get supportEdited => 'изменено';

  @override
  String get supportDeleted => 'Сообщение удалено';

  @override
  String get notSentRetry => 'Не отправлено · Повторить';

  @override
  String get userTyping => 'печатает…';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get ticketDetails => 'Детали обращения';

  @override
  String ticketCreated(String number, String time) {
    return '$number · создано $time';
  }

  @override
  String get detailStatus => 'Статус';

  @override
  String get detailTopic => 'Категория';

  @override
  String get detailSession => 'Зарядка';

  @override
  String get detailLast => 'Последнее сообщение';

  @override
  String get detailRating => 'Оценка';

  @override
  String get detailNoRating => 'Нет';

  @override
  String get detailAuthor => 'Автор';

  @override
  String get openUserCard => 'Открыть карточку';

  @override
  String get closeTicket => 'Закрыть обращение';

  @override
  String closeTicketTitle(String number) {
    return 'Закрыть обращение $number?';
  }

  @override
  String get closeTicketText =>
      'Пользователь увидит «Диалог завершён» и сможет оценить ответ. Писать в это обращение больше нельзя.';

  @override
  String ticketClosedAt(String time) {
    return 'Обращение закрыто $time';
  }

  @override
  String get agoNow => 'сейчас';

  @override
  String agoMinutes(int count) {
    return '$count мин';
  }

  @override
  String agoHours(int count) {
    return '$count ч';
  }

  @override
  String get ticketDetailsTooltip => 'Детали обращения';

  @override
  String get settingsSubtitle => 'Тарифы станций и журнал действий';

  @override
  String get settingsTariffs => 'Тарифы';

  @override
  String get settingsAudit => 'Журнал действий';

  @override
  String get tariffsTitle => 'Тарифы станций';

  @override
  String get tariffsText =>
      'Цена за кВт·ч у каждой станции. Плату за простой меняют в форме станции.';

  @override
  String get tariffsEmpty => 'Станций пока нет';

  @override
  String changePrice(int count) {
    return 'Изменить цену ($count)';
  }

  @override
  String get colIdleFee => 'Простой';

  @override
  String idlePerMinute(String price) {
    return '$price/мин';
  }

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get priceHistory => 'История цены';

  @override
  String get priceTitle => 'Новая цена';

  @override
  String get priceLabel => 'Цена за кВт·ч, ₸';

  @override
  String get priceHint => 'Например, 19,50';

  @override
  String get priceNote =>
      'Идущие зарядки досчитаются по цене на момент старта. Плата за простой не изменится.';

  @override
  String get apply => 'Применить';

  @override
  String get priceChanged => 'Цена изменена';

  @override
  String auditAction(String key, String action) {
    String _temp0 = intl.Intl.selectLogic(
      key,
      {
        'station_create': 'Станция добавлена',
        'station_update': 'Станция изменена',
        'station_tariff': 'Цена изменена',
        'station_reset': 'Перезагрузка',
        'station_photo_add': 'Фото добавлено',
        'station_photo_remove': 'Фото удалено',
        'connector_unlock': 'Коннектор разблокирован',
        'user_create': 'Пользователь добавлен',
        'user_update': 'Пользователь изменён',
        'user_delete': 'Пользователь удалён',
        'partner_profile': 'Реквизиты изменены',
        'document_add': 'Документ добавлен',
        'document_delete': 'Документ удалён',
        'opex_add': 'Расход добавлен',
        'opex_delete': 'Расход удалён',
        'month_close': 'Месяц закрыт',
        'payout_record': 'Выплата записана',
        'refund_create': 'Возврат на баланс',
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
        'station': 'Станции',
        'connector': 'Коннекторы',
        'user': 'Пользователи',
        'partner': 'Партнёры',
        'document': 'Документы',
        'opex': 'Расходы',
        'month': 'Закрытие месяца',
        'payout': 'Выплаты',
        'refund': 'Возвраты',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String get colAction => 'Действие';

  @override
  String get colWho => 'Кто';

  @override
  String get colWhat => 'Что';

  @override
  String get colChanges => 'Изменения';

  @override
  String get auditAllDays => 'Все дни';

  @override
  String get auditDeleted => 'Удалён';

  @override
  String get auditEmpty => 'Записей нет';

  @override
  String get auditEmptyText => 'Измените или сбросьте фильтры';

  @override
  String get auditOnlyThis => 'Показать только это';

  @override
  String get clearFilter => 'Сбросить фильтр';

  @override
  String get partnerCabinet => 'Кабинет партнёра';

  @override
  String get cabinetNote =>
      'Так кабинет видит партнёр: только свои станции, доход и выплаты. Цифры периода предварительные, доля считается при закрытии месяца.';

  @override
  String get backToUser => 'К карточке';

  @override
  String cabinetOnline(int count) {
    return '$count онлайн';
  }

  @override
  String cabinetShare(String month) {
    return 'Доля за $month';
  }

  @override
  String get cabinetNoShare => 'Месяцы ещё не закрыты';

  @override
  String get cabinetStations => 'Станции партнёра';

  @override
  String get cabinetNoStations => 'У партнёра нет станций';

  @override
  String get stationChargesTitle => 'Сессии зарядки';

  @override
  String get stationChargesText => 'Время заряда и оплата по каждой сессии';

  @override
  String get colStart => 'Начало';

  @override
  String get colEnd => 'Окончание';

  @override
  String get colClient => 'Клиент';

  @override
  String get clientDeleted => 'Аккаунт удалён';

  @override
  String get exportExcel => 'Экспорт в Excel';

  @override
  String get camerasSubtitle => 'Видеонаблюдение на станциях';

  @override
  String camerasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count камер',
      few: '$count камеры',
      one: '$count камера',
    );
    return '$_temp0';
  }

  @override
  String get restartCameras => 'Перезагрузить камеры';

  @override
  String get videoConnecting => 'Подключение…';

  @override
  String get videoNoSignal => 'Нет сигнала';

  @override
  String get videoFailed => 'Не удалось подключиться';

  @override
  String get videoReconnect => 'Переподключить';

  @override
  String get camerasEmptyTitle => 'Камеры ещё не подключены';

  @override
  String get camerasEmptyText =>
      'Они появятся здесь, когда к станциям подключат видеорегистраторы';

  @override
  String get allCameras => 'Все камеры';

  @override
  String stationCameras(int count) {
    return 'Камеры станции · $count';
  }

  @override
  String get cameraNotFound => 'Камера не найдена';

  @override
  String get openFullScreen => 'Открыть на весь экран';

  @override
  String get refundAction => 'Вернуть на баланс';

  @override
  String get refundTitle => 'Возврат на баланс';

  @override
  String refundSubtitle(String date, String cost) {
    return 'Зарядка $date · $cost';
  }

  @override
  String get refundAmount => 'Сумма возврата';

  @override
  String refundTooMuch(String amount) {
    return 'Не больше $amount: столько осталось вернуть';
  }

  @override
  String get refundReason => 'Причина';

  @override
  String get refundReasonHint => 'Видна в журнале аудита';

  @override
  String get refundSubmit => 'Вернуть';

  @override
  String get refundConfirmTitle => 'Вернуть деньги?';

  @override
  String refundConfirmText(String amount) {
    return '$amount уйдут на баланс клиента и уменьшат выручку станции. Отменить возврат нельзя.';
  }

  @override
  String refundDone(String amount) {
    return 'Вернули $amount на баланс клиента';
  }

  @override
  String refundedAmount(String amount) {
    return 'вернули $amount';
  }

  @override
  String get errorRefundExceedsCost =>
      'Столько не вернуть: за эту зарядку уже вернули часть. Обновите страницу';

  @override
  String get errorSessionNotRefundable =>
      'Эту зарядку нельзя вернуть: она ещё не оплачена или аккаунт удалён';
}
