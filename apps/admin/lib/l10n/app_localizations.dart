import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'ZEUS Admin'**
  String get appTitle;

  /// No description provided for @panelSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Админ-панель'**
  String get panelSubtitle;

  /// No description provided for @navSection.
  ///
  /// In ru, this message translates to:
  /// **'Управление'**
  String get navSection;

  /// No description provided for @navStations.
  ///
  /// In ru, this message translates to:
  /// **'Станции'**
  String get navStations;

  /// No description provided for @navUsers.
  ///
  /// In ru, this message translates to:
  /// **'Пользователи'**
  String get navUsers;

  /// No description provided for @navFinance.
  ///
  /// In ru, this message translates to:
  /// **'Финансы и аналитика'**
  String get navFinance;

  /// No description provided for @navLed.
  ///
  /// In ru, this message translates to:
  /// **'LED-экраны'**
  String get navLed;

  /// No description provided for @navCameras.
  ///
  /// In ru, this message translates to:
  /// **'СБ · Камеры'**
  String get navCameras;

  /// No description provided for @navSupport.
  ///
  /// In ru, this message translates to:
  /// **'Техподдержка'**
  String get navSupport;

  /// No description provided for @navSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get navSettings;

  /// No description provided for @roleAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Администратор'**
  String get roleAdmin;

  /// No description provided for @roleAccountant.
  ///
  /// In ru, this message translates to:
  /// **'Бухгалтер'**
  String get roleAccountant;

  /// No description provided for @stationsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Мониторинг и управление зарядными станциями'**
  String get stationsSubtitle;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @errorNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет подключения к интернету'**
  String get errorNetwork;

  /// No description provided for @errorUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз'**
  String get errorUnknown;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Код введён неверно'**
  String get errorOtpInvalid;

  /// No description provided for @errorOtpExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код истёк, запросите новый'**
  String get errorOtpExpired;

  /// No description provided for @errorOtpLocked.
  ///
  /// In ru, this message translates to:
  /// **'Номер заблокирован на {minutes} мин'**
  String errorOtpLocked(int minutes);

  /// No description provided for @errorRateLimited.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Повторите через {seconds} сек'**
  String errorRateLimited(int seconds);

  /// No description provided for @errorNotAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Вход только для сотрудников ZEUS'**
  String get errorNotAdmin;

  /// No description provided for @loginHeadline.
  ///
  /// In ru, this message translates to:
  /// **'Управляйте\nсетью зарядных станций'**
  String get loginHeadline;

  /// No description provided for @loginTagline.
  ///
  /// In ru, this message translates to:
  /// **'Станции, пользователи, финансы, LED-экраны\nи камеры — в одной панели ZEUS Energy.'**
  String get loginTagline;

  /// No description provided for @loginBadge.
  ///
  /// In ru, this message translates to:
  /// **'Админ-панель'**
  String get loginBadge;

  /// No description provided for @phoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер телефона'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправим SMS с кодом для входа'**
  String get phoneSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In ru, this message translates to:
  /// **'Вход доступен только сотрудникам ZEUS'**
  String get phoneHint;

  /// No description provided for @getCode.
  ///
  /// In ru, this message translates to:
  /// **'Получить код'**
  String get getCode;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @codeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите код подтверждения'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In ru, this message translates to:
  /// **'Отправили SMS на {phone}'**
  String codeSentTo(String phone);

  /// No description provided for @changeNumber.
  ///
  /// In ru, this message translates to:
  /// **'Изменить номер'**
  String get changeNumber;

  /// No description provided for @resendIn.
  ///
  /// In ru, this message translates to:
  /// **'Повторная отправка SMS через'**
  String get resendIn;

  /// No description provided for @resend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код повторно'**
  String get resend;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @codeWarning.
  ///
  /// In ru, this message translates to:
  /// **'Никому не сообщайте код — сотрудники ZEUS его не спрашивают'**
  String get codeWarning;

  /// No description provided for @copyright.
  ///
  /// In ru, this message translates to:
  /// **'© {year} ZEUS Energy'**
  String copyright(int year);

  /// No description provided for @comingSoonTitle.
  ///
  /// In ru, this message translates to:
  /// **'Раздел появится позже'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonText.
  ///
  /// In ru, this message translates to:
  /// **'Мы уже работаем над ним. Пока можно управлять станциями.'**
  String get comingSoonText;

  /// No description provided for @toStations.
  ///
  /// In ru, this message translates to:
  /// **'К станциям'**
  String get toStations;

  /// No description provided for @toFinance.
  ///
  /// In ru, this message translates to:
  /// **'К финансам'**
  String get toFinance;

  /// No description provided for @notFoundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Страница не найдена'**
  String get notFoundTitle;

  /// No description provided for @notFoundSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка 404'**
  String get notFoundSubtitle;

  /// No description provided for @notFoundHeadline.
  ///
  /// In ru, this message translates to:
  /// **'Похоже, эта станция разрядилась'**
  String get notFoundHeadline;

  /// No description provided for @notFoundText.
  ///
  /// In ru, this message translates to:
  /// **'Страница не существует или была перемещена. Проверьте адрес или вернитесь к списку станций.'**
  String get notFoundText;

  /// No description provided for @profileMenu.
  ///
  /// In ru, this message translates to:
  /// **'Меню профиля'**
  String get profileMenu;

  /// No description provided for @stationsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} станция} few{{count} станции} other{{count} станций}}'**
  String stationsCount(int count);

  /// No description provided for @searchStations.
  ///
  /// In ru, this message translates to:
  /// **'Поиск: номер, название, адрес'**
  String get searchStations;

  /// No description provided for @kpiTotal.
  ///
  /// In ru, this message translates to:
  /// **'Станций всего'**
  String get kpiTotal;

  /// No description provided for @kpiActive.
  ///
  /// In ru, this message translates to:
  /// **'Активные сейчас'**
  String get kpiActive;

  /// No description provided for @kpiCharging.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} заряжает} other{{count} заряжают}}'**
  String kpiCharging(int count);

  /// No description provided for @kpiFaulty.
  ///
  /// In ru, this message translates to:
  /// **'Неисправные'**
  String get kpiFaulty;

  /// No description provided for @kpiAttention.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка или нет связи'**
  String get kpiAttention;

  /// No description provided for @allStations.
  ///
  /// In ru, this message translates to:
  /// **'Все станции'**
  String get allStations;

  /// No description provided for @tabAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get tabAll;

  /// No description provided for @stateOnline.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн'**
  String get stateOnline;

  /// No description provided for @stateCharging.
  ///
  /// In ru, this message translates to:
  /// **'Заряжает'**
  String get stateCharging;

  /// No description provided for @tabCharging.
  ///
  /// In ru, this message translates to:
  /// **'Заряжают'**
  String get tabCharging;

  /// No description provided for @stateOffline.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн'**
  String get stateOffline;

  /// No description provided for @stateError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get stateError;

  /// No description provided for @stateDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Выключена'**
  String get stateDisabled;

  /// No description provided for @tabDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Выключены'**
  String get tabDisabled;

  /// No description provided for @colStation.
  ///
  /// In ru, this message translates to:
  /// **'Станция'**
  String get colStation;

  /// No description provided for @colStatus.
  ///
  /// In ru, this message translates to:
  /// **'Статус'**
  String get colStatus;

  /// No description provided for @colConnectors.
  ///
  /// In ru, this message translates to:
  /// **'Свободно / всего'**
  String get colConnectors;

  /// No description provided for @colPower.
  ///
  /// In ru, this message translates to:
  /// **'Мощность'**
  String get colPower;

  /// No description provided for @colTariff.
  ///
  /// In ru, this message translates to:
  /// **'Тариф'**
  String get colTariff;

  /// No description provided for @colOwner.
  ///
  /// In ru, this message translates to:
  /// **'Владелец'**
  String get colOwner;

  /// No description provided for @colEnabled.
  ///
  /// In ru, this message translates to:
  /// **'Вкл'**
  String get colEnabled;

  /// No description provided for @colActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия'**
  String get colActions;

  /// No description provided for @disabledHint.
  ///
  /// In ru, this message translates to:
  /// **'Выключенная станция не принимает зарядки. В приложении клиента она показывается серым пином с плашкой «Недоступна».'**
  String get disabledHint;

  /// No description provided for @powerKw.
  ///
  /// In ru, this message translates to:
  /// **'{power} кВт'**
  String powerKw(int power);

  /// No description provided for @tariffPerKwh.
  ///
  /// In ru, this message translates to:
  /// **'{price}/кВт·ч'**
  String tariffPerKwh(String price);

  /// No description provided for @ownerPartner.
  ///
  /// In ru, this message translates to:
  /// **'Партнёр'**
  String get ownerPartner;

  /// No description provided for @shownOf.
  ///
  /// In ru, this message translates to:
  /// **'Показано {shown} из {total, plural, one{{total} станции} other{{total} станций}}'**
  String shownOf(int shown, int total);

  /// No description provided for @prevPage.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущая страница'**
  String get prevPage;

  /// No description provided for @nextPage.
  ///
  /// In ru, this message translates to:
  /// **'Следующая страница'**
  String get nextPage;

  /// No description provided for @reset.
  ///
  /// In ru, this message translates to:
  /// **'Перезагрузить'**
  String get reset;

  /// No description provided for @resetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Перезагрузить {number}?'**
  String resetTitle(String number);

  /// No description provided for @resetText.
  ///
  /// In ru, this message translates to:
  /// **'Станция будет недоступна 1–2 минуты.'**
  String get resetText;

  /// No description provided for @resetCharging.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Сейчас идёт {count} зарядка ({details}) — она будет завершена, клиент получит чек.} few{Сейчас идут {count} зарядки ({details}) — они будут завершены, клиенты получат чеки.} other{Сейчас идут {count} зарядок ({details}) — они будут завершены, клиенты получат чеки.}}'**
  String resetCharging(int count, String details);

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @chargeOnConnector.
  ///
  /// In ru, this message translates to:
  /// **'коннектор {number}, {minutes} мин'**
  String chargeOnConnector(int number, int minutes);

  /// No description provided for @chargeMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{minutes} мин'**
  String chargeMinutes(int minutes);

  /// No description provided for @resetAccepted.
  ///
  /// In ru, this message translates to:
  /// **'{number} перезагружается'**
  String resetAccepted(String number);

  /// No description provided for @resetRejected.
  ///
  /// In ru, this message translates to:
  /// **'{number}: станция отказала ({reason})'**
  String resetRejected(String number, String reason);

  /// No description provided for @resetFailed.
  ///
  /// In ru, this message translates to:
  /// **'{number}: станция не ответила, попробуйте позже'**
  String resetFailed(String number);

  /// No description provided for @errorStationOffline.
  ///
  /// In ru, this message translates to:
  /// **'Станция не на связи'**
  String get errorStationOffline;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Станции не найдены'**
  String get nothingFound;

  /// No description provided for @nothingFoundText.
  ///
  /// In ru, this message translates to:
  /// **'Измените запрос, фильтры или вкладку.'**
  String get nothingFoundText;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @filters.
  ///
  /// In ru, this message translates to:
  /// **'Фильтры'**
  String get filters;

  /// No description provided for @resetAll.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить всё'**
  String get resetAll;

  /// No description provided for @resetFilters.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get resetFilters;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @filterOwner.
  ///
  /// In ru, this message translates to:
  /// **'Владелец'**
  String get filterOwner;

  /// No description provided for @ownerPartners.
  ///
  /// In ru, this message translates to:
  /// **'Партнёры'**
  String get ownerPartners;

  /// No description provided for @filterType.
  ///
  /// In ru, this message translates to:
  /// **'Тип разъёма'**
  String get filterType;

  /// No description provided for @filterMore.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительно'**
  String get filterMore;

  /// No description provided for @filterBarrier.
  ///
  /// In ru, this message translates to:
  /// **'Есть шлагбаум'**
  String get filterBarrier;

  /// No description provided for @filterBarrierHint.
  ///
  /// In ru, this message translates to:
  /// **'Въезд по звонку'**
  String get filterBarrierHint;

  /// No description provided for @filterIdleFee.
  ///
  /// In ru, this message translates to:
  /// **'Включена плата за простой'**
  String get filterIdleFee;

  /// No description provided for @filterShowDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Показывать выключенные'**
  String get filterShowDisabled;

  /// No description provided for @allPartners.
  ///
  /// In ru, this message translates to:
  /// **'Все партнёры'**
  String get allPartners;

  /// No description provided for @partnerStations.
  ///
  /// In ru, this message translates to:
  /// **'{name} · {count, plural, one{{count} станция} few{{count} станции} other{{count} станций}}'**
  String partnerStations(String name, int count);

  /// No description provided for @showStations.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Нет станций} one{Показать {count} станцию} few{Показать {count} станции} other{Показать {count} станций}}'**
  String showStations(int count);

  /// No description provided for @quickView.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый просмотр'**
  String get quickView;

  /// No description provided for @connectorsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Коннекторы'**
  String get connectorsTitle;

  /// No description provided for @infoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Информация'**
  String get infoTitle;

  /// No description provided for @chargingOf.
  ///
  /// In ru, this message translates to:
  /// **'Заряжает · {charging} из {total}'**
  String chargingOf(int charging, int total);

  /// No description provided for @linkOk.
  ///
  /// In ru, this message translates to:
  /// **'На связи'**
  String get linkOk;

  /// No description provided for @connAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Свободен'**
  String get connAvailable;

  /// No description provided for @connOccupied.
  ///
  /// In ru, this message translates to:
  /// **'Занят'**
  String get connOccupied;

  /// No description provided for @connCharging.
  ///
  /// In ru, this message translates to:
  /// **'Заряжает'**
  String get connCharging;

  /// No description provided for @connFaulted.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get connFaulted;

  /// No description provided for @connUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Недоступен'**
  String get connUnavailable;

  /// No description provided for @connOffline.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи'**
  String get connOffline;

  /// No description provided for @offlineTitle.
  ///
  /// In ru, this message translates to:
  /// **'{number} не на связи'**
  String offlineTitle(String number);

  /// No description provided for @offlineText.
  ///
  /// In ru, this message translates to:
  /// **'Статусы коннекторов могут быть неактуальны.'**
  String get offlineText;

  /// No description provided for @financeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Общий доход, потребление и доход по станциям'**
  String get financeSubtitle;

  /// No description provided for @periodName.
  ///
  /// In ru, this message translates to:
  /// **'{period, select, day{День} week{Неделя} month{Месяц} other{Год}}'**
  String periodName(String period);

  /// No description provided for @pickDate.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать дату'**
  String get pickDate;

  /// No description provided for @trendToPrevious.
  ///
  /// In ru, this message translates to:
  /// **'{percent}% {period, select, day{к предыдущему дню} week{к прошлой неделе} month{к прошлому месяцу} other{к прошлому году}}'**
  String trendToPrevious(String percent, String period);

  /// No description provided for @kpiRevenue.
  ///
  /// In ru, this message translates to:
  /// **'{period, select, day{Общий доход за день} week{Общий доход за неделю} month{Общий доход за месяц} other{Общий доход за год}}'**
  String kpiRevenue(String period);

  /// No description provided for @kpiToday.
  ///
  /// In ru, this message translates to:
  /// **'Доход сегодня'**
  String get kpiToday;

  /// No description provided for @kpiEnergy.
  ///
  /// In ru, this message translates to:
  /// **'Продано энергии'**
  String get kpiEnergy;

  /// No description provided for @kpiSessions.
  ///
  /// In ru, this message translates to:
  /// **'Зарядок'**
  String get kpiSessions;

  /// No description provided for @averageCheck.
  ///
  /// In ru, this message translates to:
  /// **'Ср. чек {amount}'**
  String averageCheck(String amount);

  /// No description provided for @energyKwh.
  ///
  /// In ru, this message translates to:
  /// **'{value} кВт·ч'**
  String energyKwh(String value);

  /// No description provided for @revenueTitle.
  ///
  /// In ru, this message translates to:
  /// **'Общий доход'**
  String get revenueTitle;

  /// No description provided for @byUnit.
  ///
  /// In ru, this message translates to:
  /// **'{unit, select, hour{По часам} day{По дням} other{По месяцам}}'**
  String byUnit(String unit);

  /// No description provided for @averageRevenue.
  ///
  /// In ru, this message translates to:
  /// **'{unit, select, hour{Среднее в час} day{Среднее в день} other{Среднее в месяц}}'**
  String averageRevenue(String unit);

  /// No description provided for @bestBucket.
  ///
  /// In ru, this message translates to:
  /// **'{unit, select, hour{Лучший час} day{Лучший день} other{Лучший месяц}}'**
  String bestBucket(String unit);

  /// No description provided for @averageShort.
  ///
  /// In ru, this message translates to:
  /// **'Ср. {value}'**
  String averageShort(String value);

  /// No description provided for @sessionsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} зарядка} few{{count} зарядки} other{{count} зарядок}}'**
  String sessionsCount(int count);

  /// No description provided for @noRevenue.
  ///
  /// In ru, this message translates to:
  /// **'За этот период дохода нет'**
  String get noRevenue;

  /// No description provided for @incomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Доход по станциям'**
  String get incomeTitle;

  /// No description provided for @topStations.
  ///
  /// In ru, this message translates to:
  /// **'Топ-5'**
  String get topStations;

  /// No description provided for @colEnergy.
  ///
  /// In ru, this message translates to:
  /// **'Потребление'**
  String get colEnergy;

  /// No description provided for @colIncome.
  ///
  /// In ru, this message translates to:
  /// **'Доход'**
  String get colIncome;

  /// No description provided for @colShare.
  ///
  /// In ru, this message translates to:
  /// **'Доля в доходе'**
  String get colShare;

  /// No description provided for @incomeHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на станцию: расходы, доля партнёра, закрытие месяца'**
  String get incomeHint;

  /// No description provided for @prevMonth.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий месяц'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In ru, this message translates to:
  /// **'Следующий месяц'**
  String get nextMonth;

  /// No description provided for @monthOpen.
  ///
  /// In ru, this message translates to:
  /// **'Предварительно'**
  String get monthOpen;

  /// No description provided for @monthClosedAt.
  ///
  /// In ru, this message translates to:
  /// **'Закрыт {date}'**
  String monthClosedAt(String date);

  /// No description provided for @monthRevenue.
  ///
  /// In ru, this message translates to:
  /// **'Выручка за месяц'**
  String get monthRevenue;

  /// No description provided for @opexTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расходы на станцию'**
  String get opexTitle;

  /// No description provided for @opexEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Расходов за месяц ещё нет'**
  String get opexEmpty;

  /// No description provided for @opexTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого расходов'**
  String get opexTotal;

  /// No description provided for @opexItem.
  ///
  /// In ru, this message translates to:
  /// **'Статья, например реклама'**
  String get opexItem;

  /// No description provided for @opexAmount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма, ₸'**
  String get opexAmount;

  /// No description provided for @opexAmountInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Сумма больше нуля, не больше двух знаков после запятой'**
  String get opexAmountInvalid;

  /// No description provided for @opexAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get opexAdd;

  /// No description provided for @opexDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить статью'**
  String get opexDelete;

  /// No description provided for @opexDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить статью расходов?'**
  String get opexDeleteTitle;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @partnerShare.
  ///
  /// In ru, this message translates to:
  /// **'Доля партнёра'**
  String get partnerShare;

  /// No description provided for @shareBase.
  ///
  /// In ru, this message translates to:
  /// **'Выручка минус расходы'**
  String get shareBase;

  /// No description provided for @partnerRate.
  ///
  /// In ru, this message translates to:
  /// **'Ставка партнёра'**
  String get partnerRate;

  /// No description provided for @shareToAccrue.
  ///
  /// In ru, this message translates to:
  /// **'К начислению'**
  String get shareToAccrue;

  /// No description provided for @shareAccrued.
  ///
  /// In ru, this message translates to:
  /// **'Начислено'**
  String get shareAccrued;

  /// No description provided for @closeMonth.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть месяц'**
  String get closeMonth;

  /// No description provided for @closeMonthTitle.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть месяц: {month}?'**
  String closeMonthTitle(String month);

  /// No description provided for @closeMonthText.
  ///
  /// In ru, this message translates to:
  /// **'{station}: партнёру будет начислено {share}. Отменить закрытие нельзя, расходы за этот месяц больше не изменить.'**
  String closeMonthText(String station, String share);

  /// No description provided for @closeBlockZeus.
  ///
  /// In ru, this message translates to:
  /// **'Станция ZEUS: доли партнёра нет, закрывать месяц не нужно'**
  String get closeBlockZeus;

  /// No description provided for @closeBlockRunning.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть можно после окончания месяца'**
  String get closeBlockRunning;

  /// No description provided for @closeBlockNoOpex.
  ///
  /// In ru, this message translates to:
  /// **'Внесите расходы: без них месяц не закрывается'**
  String get closeBlockNoOpex;

  /// No description provided for @errorMonthClosed.
  ///
  /// In ru, this message translates to:
  /// **'Месяц уже закрыт, расходы не изменить'**
  String get errorMonthClosed;

  /// No description provided for @partnersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выплаты партнёрам'**
  String get partnersTitle;

  /// No description provided for @partnersHint.
  ///
  /// In ru, this message translates to:
  /// **'Долг на сегодня. Нажмите на партнёра: реквизиты, запись выплаты, история'**
  String get partnersHint;

  /// No description provided for @partnersEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Партнёрских станций пока нет'**
  String get partnersEmpty;

  /// No description provided for @stationsOf.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} станция} few{{count} станции} other{{count} станций}}'**
  String stationsOf(int count);

  /// No description provided for @lastPayout.
  ///
  /// In ru, this message translates to:
  /// **'Последняя: {date}'**
  String lastPayout(String date);

  /// No description provided for @owed.
  ///
  /// In ru, this message translates to:
  /// **'К выплате'**
  String get owed;

  /// No description provided for @owedAmount.
  ///
  /// In ru, this message translates to:
  /// **'К выплате {amount}'**
  String owedAmount(String amount);

  /// No description provided for @nothingOwed.
  ///
  /// In ru, this message translates to:
  /// **'Долга нет. Он появится после закрытия месяца станции'**
  String get nothingOwed;

  /// No description provided for @requisites.
  ///
  /// In ru, this message translates to:
  /// **'Реквизиты'**
  String get requisites;

  /// No description provided for @requisitesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Реквизиты не заполнены, их вносит администратор'**
  String get requisitesEmpty;

  /// No description provided for @requisitesFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить реквизиты'**
  String get requisitesFailed;

  /// No description provided for @reqCompany.
  ///
  /// In ru, this message translates to:
  /// **'Получатель'**
  String get reqCompany;

  /// No description provided for @reqTaxId.
  ///
  /// In ru, this message translates to:
  /// **'БИН / ИНН'**
  String get reqTaxId;

  /// No description provided for @reqBank.
  ///
  /// In ru, this message translates to:
  /// **'Банк'**
  String get reqBank;

  /// No description provided for @reqAccount.
  ///
  /// In ru, this message translates to:
  /// **'Счёт'**
  String get reqAccount;

  /// No description provided for @reqContract.
  ///
  /// In ru, this message translates to:
  /// **'Договор'**
  String get reqContract;

  /// No description provided for @newPayout.
  ///
  /// In ru, this message translates to:
  /// **'Новая выплата'**
  String get newPayout;

  /// No description provided for @payoutReference.
  ///
  /// In ru, this message translates to:
  /// **'№ платёжного поручения'**
  String get payoutReference;

  /// No description provided for @paidOn.
  ///
  /// In ru, this message translates to:
  /// **'Переведено {date}'**
  String paidOn(String date);

  /// No description provided for @recordPayout.
  ///
  /// In ru, this message translates to:
  /// **'Записать выплату'**
  String get recordPayout;

  /// No description provided for @recordPayoutTitle.
  ///
  /// In ru, this message translates to:
  /// **'Записать выплату?'**
  String get recordPayoutTitle;

  /// No description provided for @recordPayoutText.
  ///
  /// In ru, this message translates to:
  /// **'{partner}: {amount}, поручение № {reference} от {date}. Запись нельзя изменить или удалить. Деньги ZEUS не переводит, перевод уже должен быть сделан в банке.'**
  String recordPayoutText(
    String partner,
    String amount,
    String reference,
    String date,
  );

  /// No description provided for @payoutsHistory.
  ///
  /// In ru, this message translates to:
  /// **'История выплат'**
  String get payoutsHistory;

  /// No description provided for @payoutsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Выплат ещё не было'**
  String get payoutsEmpty;

  /// No description provided for @payoutLine.
  ///
  /// In ru, this message translates to:
  /// **'{date} · № {reference}'**
  String payoutLine(String date, String reference);

  /// No description provided for @errorPayoutExceedsOwed.
  ///
  /// In ru, this message translates to:
  /// **'Сумма больше долга перед партнёром'**
  String get errorPayoutExceedsOwed;

  /// No description provided for @errorPayoutDuplicate.
  ///
  /// In ru, this message translates to:
  /// **'Поручение с этим номером уже внесено'**
  String get errorPayoutDuplicate;

  /// No description provided for @roleClient.
  ///
  /// In ru, this message translates to:
  /// **'Клиент'**
  String get roleClient;

  /// No description provided for @roleAdminText.
  ///
  /// In ru, this message translates to:
  /// **'Полный доступ'**
  String get roleAdminText;

  /// No description provided for @rolePartnerText.
  ///
  /// In ru, this message translates to:
  /// **'Свои станции и финансы'**
  String get rolePartnerText;

  /// No description provided for @roleClientText.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка и баланс'**
  String get roleClientText;

  /// No description provided for @roleAccountantText.
  ///
  /// In ru, this message translates to:
  /// **'Финансы и выплаты'**
  String get roleAccountantText;

  /// No description provided for @usersSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Админы, партнёры и клиенты'**
  String get usersSubtitle;

  /// No description provided for @searchUsers.
  ///
  /// In ru, this message translates to:
  /// **'Имя или телефон'**
  String get searchUsers;

  /// No description provided for @tabAdmins.
  ///
  /// In ru, this message translates to:
  /// **'Админы'**
  String get tabAdmins;

  /// No description provided for @tabAccountants.
  ///
  /// In ru, this message translates to:
  /// **'Бухгалтеры'**
  String get tabAccountants;

  /// No description provided for @tabClients.
  ///
  /// In ru, this message translates to:
  /// **'Клиенты'**
  String get tabClients;

  /// No description provided for @addUser.
  ///
  /// In ru, this message translates to:
  /// **'Добавить пользователя'**
  String get addUser;

  /// No description provided for @kpiUsers.
  ///
  /// In ru, this message translates to:
  /// **'Всего пользователей'**
  String get kpiUsers;

  /// No description provided for @kpiBalances.
  ///
  /// In ru, this message translates to:
  /// **'Балансы клиентов'**
  String get kpiBalances;

  /// No description provided for @kpiAverage.
  ///
  /// In ru, this message translates to:
  /// **'Ср. {amount}'**
  String kpiAverage(String amount);

  /// No description provided for @allUsers.
  ///
  /// In ru, this message translates to:
  /// **'Все пользователи'**
  String get allUsers;

  /// No description provided for @colUser.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь'**
  String get colUser;

  /// No description provided for @colRole.
  ///
  /// In ru, this message translates to:
  /// **'Роль'**
  String get colRole;

  /// No description provided for @colPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get colPhone;

  /// No description provided for @colBalance.
  ///
  /// In ru, this message translates to:
  /// **'Баланс'**
  String get colBalance;

  /// No description provided for @colCharges.
  ///
  /// In ru, this message translates to:
  /// **'Зарядок'**
  String get colCharges;

  /// No description provided for @colRegistered.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get colRegistered;

  /// No description provided for @userActive.
  ///
  /// In ru, this message translates to:
  /// **'Активен'**
  String get userActive;

  /// No description provided for @userBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Заблокирован'**
  String get userBlocked;

  /// No description provided for @usersNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Пользователи не найдены'**
  String get usersNotFound;

  /// No description provided for @usersNotFoundText.
  ///
  /// In ru, this message translates to:
  /// **'Измените запрос или вкладку.'**
  String get usersNotFoundText;

  /// No description provided for @usersShown.
  ///
  /// In ru, this message translates to:
  /// **'Показано {shown} из {total}'**
  String usersShown(int shown, int total);

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @newUser.
  ///
  /// In ru, this message translates to:
  /// **'Новый пользователь'**
  String get newUser;

  /// No description provided for @newUserHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите роль и заполните данные. Роль потом не изменить'**
  String get newUserHint;

  /// No description provided for @userName.
  ///
  /// In ru, this message translates to:
  /// **'ФИО или компания'**
  String get userName;

  /// No description provided for @userNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно заполнить позже'**
  String get userNameHint;

  /// No description provided for @userPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон для входа'**
  String get userPhone;

  /// No description provided for @userPhoneInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Номер Казахстана (+7) или Кыргызстана (+996) целиком'**
  String get userPhoneInvalid;

  /// No description provided for @addRole.
  ///
  /// In ru, this message translates to:
  /// **'{role, select, admin{Добавить администратора} partner{Добавить партнёра} accountant{Добавить бухгалтера} other{Добавить клиента}}'**
  String addRole(String role);

  /// No description provided for @editUser.
  ///
  /// In ru, this message translates to:
  /// **'Данные пользователя'**
  String get editUser;

  /// No description provided for @userBlockedText.
  ///
  /// In ru, this message translates to:
  /// **'Войти нельзя, открытый вход закроется в течение 15 минут. Идущая зарядка не остановится'**
  String get userBlockedText;

  /// No description provided for @deleteUserTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить: {name}?'**
  String deleteUserTitle(String name);

  /// No description provided for @deleteUserText.
  ///
  /// In ru, this message translates to:
  /// **'{role, select, client{Аккаунт удалится без возможности восстановления. Его зарядки останутся в истории станций.} other{Аккаунт удалится без возможности восстановления.}}'**
  String deleteUserText(String role);

  /// No description provided for @errorUserExists.
  ///
  /// In ru, this message translates to:
  /// **'С этим номером уже есть аккаунт с такой ролью'**
  String get errorUserExists;

  /// No description provided for @errorBalanceNotZero.
  ///
  /// In ru, this message translates to:
  /// **'Удалить нельзя: на счёте есть деньги'**
  String get errorBalanceNotZero;

  /// No description provided for @errorPartnerHasHistory.
  ///
  /// In ru, this message translates to:
  /// **'Удалить нельзя: у партнёра есть станции, начисления или выплаты. Его можно заблокировать'**
  String get errorPartnerHasHistory;

  /// No description provided for @errorCannotChangeSelf.
  ///
  /// In ru, this message translates to:
  /// **'Свой аккаунт нельзя заблокировать или удалить'**
  String get errorCannotChangeSelf;

  /// No description provided for @backToUsers.
  ///
  /// In ru, this message translates to:
  /// **'К пользователям'**
  String get backToUsers;

  /// No description provided for @userNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь не найден. Возможно, его удалили'**
  String get userNotFound;

  /// No description provided for @block.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get unblock;

  /// No description provided for @blockUserTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать: {name}?'**
  String blockUserTitle(String name);

  /// No description provided for @kpiConsumed.
  ///
  /// In ru, this message translates to:
  /// **'Потреблено'**
  String get kpiConsumed;

  /// No description provided for @kpiSpent.
  ///
  /// In ru, this message translates to:
  /// **'Потрачено'**
  String get kpiSpent;

  /// No description provided for @kpiAverageCharge.
  ///
  /// In ru, this message translates to:
  /// **'Средняя сессия'**
  String get kpiAverageCharge;

  /// No description provided for @chargingNow.
  ///
  /// In ru, this message translates to:
  /// **'Заряжается сейчас'**
  String get chargingNow;

  /// No description provided for @connectorNumber.
  ///
  /// In ru, this message translates to:
  /// **'коннектор {number}'**
  String connectorNumber(int number);

  /// No description provided for @chargeSince.
  ///
  /// In ru, this message translates to:
  /// **'С {time}'**
  String chargeSince(String time);

  /// No description provided for @batteryPercent.
  ///
  /// In ru, this message translates to:
  /// **'батарея {percent}%'**
  String batteryPercent(int percent);

  /// No description provided for @chargesTitle.
  ///
  /// In ru, this message translates to:
  /// **'История зарядок'**
  String get chargesTitle;

  /// No description provided for @chargesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Зарядок ещё не было'**
  String get chargesEmpty;

  /// No description provided for @showMore.
  ///
  /// In ru, this message translates to:
  /// **'Показать ещё'**
  String get showMore;

  /// No description provided for @colDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get colDate;

  /// No description provided for @colConnector.
  ///
  /// In ru, this message translates to:
  /// **'Коннектор'**
  String get colConnector;

  /// No description provided for @colTime.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get colTime;

  /// No description provided for @colAmount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма'**
  String get colAmount;

  /// No description provided for @chargeActive.
  ///
  /// In ru, this message translates to:
  /// **'Идёт'**
  String get chargeActive;

  /// No description provided for @chargeCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Завершена'**
  String get chargeCompleted;

  /// No description provided for @chargeInterrupted.
  ///
  /// In ru, this message translates to:
  /// **'Прервана'**
  String get chargeInterrupted;

  /// No description provided for @fill.
  ///
  /// In ru, this message translates to:
  /// **'Заполнить'**
  String get fill;

  /// No description provided for @partnerReqEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Реквизиты не заполнены: бухгалтеру некуда перевести выплату, а партнёр не видит условия договора'**
  String get partnerReqEmpty;

  /// No description provided for @partnerReqTitle.
  ///
  /// In ru, this message translates to:
  /// **'Реквизиты партнёра'**
  String get partnerReqTitle;

  /// No description provided for @partnerReqHint.
  ///
  /// In ru, this message translates to:
  /// **'Партнёр увидит их в приложении. Изменение пишется в журнал аудита'**
  String get partnerReqHint;

  /// No description provided for @reqContact.
  ///
  /// In ru, this message translates to:
  /// **'Контактное лицо'**
  String get reqContact;

  /// No description provided for @reqEmail.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get reqEmail;

  /// No description provided for @reqContractNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер договора'**
  String get reqContractNumber;

  /// No description provided for @contractFrom.
  ///
  /// In ru, this message translates to:
  /// **'Начало договора'**
  String get contractFrom;

  /// No description provided for @contractTo.
  ///
  /// In ru, this message translates to:
  /// **'Окончание договора'**
  String get contractTo;

  /// No description provided for @contractOpenEnded.
  ///
  /// In ru, this message translates to:
  /// **'Бессрочный'**
  String get contractOpenEnded;

  /// No description provided for @makeOpenEnded.
  ///
  /// In ru, this message translates to:
  /// **'Сделать бессрочным'**
  String get makeOpenEnded;

  /// No description provided for @taxIdInvalid.
  ///
  /// In ru, this message translates to:
  /// **'12 цифр (БИН) или 14 цифр (ИНН)'**
  String get taxIdInvalid;

  /// No description provided for @emailInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте адрес'**
  String get emailInvalid;

  /// No description provided for @accountInvalid.
  ///
  /// In ru, this message translates to:
  /// **'От 8 до 34 латинских букв и цифр'**
  String get accountInvalid;

  /// No description provided for @contractToInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Раньше начала договора'**
  String get contractToInvalid;

  /// No description provided for @documentsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Документы'**
  String get documentsTitle;

  /// No description provided for @documentsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Документов ещё нет. Загрузите договор в PDF, до 10 МБ'**
  String get documentsEmpty;

  /// No description provided for @uploadPdf.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить PDF'**
  String get uploadPdf;

  /// No description provided for @newDocument.
  ///
  /// In ru, this message translates to:
  /// **'Новый документ'**
  String get newDocument;

  /// No description provided for @documentName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get documentName;

  /// No description provided for @upload.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить'**
  String get upload;

  /// No description provided for @documentSize.
  ///
  /// In ru, this message translates to:
  /// **'{size} МБ'**
  String documentSize(String size);

  /// No description provided for @deleteDocumentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить документ?'**
  String get deleteDocumentTitle;

  /// No description provided for @deleteDocumentText.
  ///
  /// In ru, this message translates to:
  /// **'«{title}» пропадёт у партнёра в приложении. Восстановить файл нельзя.'**
  String deleteDocumentText(String title);

  /// No description provided for @errorUnsupportedDocument.
  ///
  /// In ru, this message translates to:
  /// **'Нужен файл PDF'**
  String get errorUnsupportedDocument;

  /// No description provided for @errorPayloadTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Файл слишком большой'**
  String get errorPayloadTooLarge;

  /// No description provided for @errorStorageUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Хранилище файлов недоступно. Попробуйте позже'**
  String get errorStorageUnavailable;

  /// No description provided for @backToStations.
  ///
  /// In ru, this message translates to:
  /// **'К станциям'**
  String get backToStations;

  /// No description provided for @openStation.
  ///
  /// In ru, this message translates to:
  /// **'Открыть станцию'**
  String get openStation;

  /// No description provided for @addStation.
  ///
  /// In ru, this message translates to:
  /// **'Добавить станцию'**
  String get addStation;

  /// No description provided for @stationNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Станция не найдена. Возможно, её удалили'**
  String get stationNotFound;

  /// No description provided for @stationOn.
  ///
  /// In ru, this message translates to:
  /// **'Станция включена'**
  String get stationOn;

  /// No description provided for @stationOff.
  ///
  /// In ru, this message translates to:
  /// **'Станция выключена'**
  String get stationOff;

  /// No description provided for @kpiPower.
  ///
  /// In ru, this message translates to:
  /// **'Мощность'**
  String get kpiPower;

  /// No description provided for @kpiChargeTime.
  ///
  /// In ru, this message translates to:
  /// **'Время заряда'**
  String get kpiChargeTime;

  /// No description provided for @kpiAverageSession.
  ///
  /// In ru, this message translates to:
  /// **'Ср. сессия {minutes} мин'**
  String kpiAverageSession(int minutes);

  /// No description provided for @hoursMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{hours} ч {minutes} мин'**
  String hoursMinutes(int hours, int minutes);

  /// No description provided for @kpiCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Завершено зарядок'**
  String get kpiCompleted;

  /// No description provided for @kpiInterrupted.
  ///
  /// In ru, this message translates to:
  /// **'{count} прервано'**
  String kpiInterrupted(int count);

  /// No description provided for @consumptionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Количество потребления'**
  String get consumptionTitle;

  /// No description provided for @peakBucket.
  ///
  /// In ru, this message translates to:
  /// **'{unit, select, hour{Пиковый час} day{Пиковый день} other{Пиковый месяц}}'**
  String peakBucket(String unit);

  /// No description provided for @noEnergy.
  ///
  /// In ru, this message translates to:
  /// **'За этот период зарядок не было'**
  String get noEnergy;

  /// No description provided for @unlockConnector.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get unlockConnector;

  /// No description provided for @unlockTitle.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать коннектор {number}?'**
  String unlockTitle(int number);

  /// No description provided for @unlockText.
  ///
  /// In ru, this message translates to:
  /// **'{number} отпустит кабель. Используйте, если клиент не может его вынуть.'**
  String unlockText(String number);

  /// No description provided for @unlockCharging.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас на нём идёт зарядка — она остановится.'**
  String get unlockCharging;

  /// No description provided for @unlockAccepted.
  ///
  /// In ru, this message translates to:
  /// **'{number}: коннектор разблокирован'**
  String unlockAccepted(String number);

  /// No description provided for @stationInfoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Информация о станции'**
  String get stationInfoTitle;

  /// No description provided for @stationNo.
  ///
  /// In ru, this message translates to:
  /// **'Номер станции'**
  String get stationNo;

  /// No description provided for @stationName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get stationName;

  /// No description provided for @stationAddress.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get stationAddress;

  /// No description provided for @stationOcppId.
  ///
  /// In ru, this message translates to:
  /// **'OCPP ID'**
  String get stationOcppId;

  /// No description provided for @stationBarrier.
  ///
  /// In ru, this message translates to:
  /// **'Шлагбаум'**
  String get stationBarrier;

  /// No description provided for @barrierNone.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get barrierNone;

  /// No description provided for @barrierNoNumber.
  ///
  /// In ru, this message translates to:
  /// **'Есть, номера пока нет'**
  String get barrierNoNumber;

  /// No description provided for @stationIdleFee.
  ///
  /// In ru, this message translates to:
  /// **'Плата за простой'**
  String get stationIdleFee;

  /// No description provided for @perMinute.
  ///
  /// In ru, this message translates to:
  /// **'{price}/мин'**
  String perMinute(String price);

  /// No description provided for @photosTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get photosTitle;

  /// No description provided for @photosEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Фото ещё нет. JPEG, PNG или WebP до 5 МБ, не больше 10'**
  String get photosEmpty;

  /// No description provided for @photoFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить фото'**
  String get photoFailed;

  /// No description provided for @deletePhotoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить фото?'**
  String get deletePhotoTitle;

  /// No description provided for @deletePhotoText.
  ///
  /// In ru, this message translates to:
  /// **'Клиенты перестанут видеть его в карточке станции. Восстановить файл нельзя.'**
  String get deletePhotoText;

  /// No description provided for @newStation.
  ///
  /// In ru, this message translates to:
  /// **'Новая станция'**
  String get newStation;

  /// No description provided for @stationStep.
  ///
  /// In ru, this message translates to:
  /// **'Шаг {step} из 3 · {title}'**
  String stationStep(int step, String title);

  /// No description provided for @stepBasic.
  ///
  /// In ru, this message translates to:
  /// **'Основное'**
  String get stepBasic;

  /// No description provided for @stepConnection.
  ///
  /// In ru, this message translates to:
  /// **'Подключение'**
  String get stepConnection;

  /// No description provided for @nextStep.
  ///
  /// In ru, this message translates to:
  /// **'Далее · {title}'**
  String nextStep(String title);

  /// No description provided for @createStation.
  ///
  /// In ru, this message translates to:
  /// **'Создать станцию'**
  String get createStation;

  /// No description provided for @stationNoInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Целое число от 1'**
  String get stationNoInvalid;

  /// No description provided for @stationNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, Манаса'**
  String get stationNameHint;

  /// No description provided for @stationAddressHint.
  ///
  /// In ru, this message translates to:
  /// **'Город, улица, дом'**
  String get stationAddressHint;

  /// No description provided for @stationPoint.
  ///
  /// In ru, this message translates to:
  /// **'Координаты'**
  String get stationPoint;

  /// No description provided for @stationPointInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Широта и долгота через запятую: 43.2380, 76.9450'**
  String get stationPointInvalid;

  /// No description provided for @rateInvalid.
  ///
  /// In ru, this message translates to:
  /// **'От 0 до 100, не больше двух знаков после запятой'**
  String get rateInvalid;

  /// No description provided for @partnersFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить партнёров'**
  String get partnersFailed;

  /// No description provided for @stationActiveText.
  ///
  /// In ru, this message translates to:
  /// **'Выключенная остаётся на карте, но новые зарядки не принимает'**
  String get stationActiveText;

  /// No description provided for @addConnector.
  ///
  /// In ru, this message translates to:
  /// **'Добавить коннектор'**
  String get addConnector;

  /// No description provided for @connectorNo.
  ///
  /// In ru, this message translates to:
  /// **'№ {number}'**
  String connectorNo(int number);

  /// No description provided for @connectorType.
  ///
  /// In ru, this message translates to:
  /// **'Тип'**
  String get connectorType;

  /// No description provided for @connectorCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Ток'**
  String get connectorCurrent;

  /// No description provided for @connectorPower.
  ///
  /// In ru, this message translates to:
  /// **'Мощность, кВт'**
  String get connectorPower;

  /// No description provided for @powerInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Больше 0, до 1000'**
  String get powerInvalid;

  /// No description provided for @connectorsHint.
  ///
  /// In ru, this message translates to:
  /// **'Номер — это номер разъёма внутри станции (OCPP connectorId)'**
  String get connectorsHint;

  /// No description provided for @pricePerKwhLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тариф, ₸ за кВт·ч'**
  String get pricePerKwhLabel;

  /// No description provided for @idleFeeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Простой, ₸ в минуту'**
  String get idleFeeLabel;

  /// No description provided for @idleFeeHint.
  ///
  /// In ru, this message translates to:
  /// **'Пока только сохраняется: за простой деньги не списываются'**
  String get idleFeeHint;

  /// No description provided for @optional.
  ///
  /// In ru, this message translates to:
  /// **'Необязательно'**
  String get optional;

  /// No description provided for @ocppIdHint.
  ///
  /// In ru, this message translates to:
  /// **'Должен совпадать с chargeBoxId в настройках станции'**
  String get ocppIdHint;

  /// No description provided for @ocppIdInvalid.
  ///
  /// In ru, this message translates to:
  /// **'До 48 знаков: латиница, цифры, точка, дефис, подчёркивание'**
  String get ocppIdInvalid;

  /// No description provided for @barrierPhonesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Телефоны шлагбаума'**
  String get barrierPhonesLabel;

  /// No description provided for @barrierPhonesInvalid.
  ///
  /// In ru, this message translates to:
  /// **'До 5 номеров +7 через запятую'**
  String get barrierPhonesInvalid;

  /// No description provided for @barrierPhonesHint.
  ///
  /// In ru, this message translates to:
  /// **'Через запятую. Номер можно добавить позже'**
  String get barrierPhonesHint;

  /// No description provided for @errorStationExists.
  ///
  /// In ru, this message translates to:
  /// **'Станция с таким номером или OCPP ID уже есть'**
  String get errorStationExists;

  /// No description provided for @errorConnectorInUse.
  ///
  /// In ru, this message translates to:
  /// **'Коннектор нельзя убрать: на нём уже были зарядки'**
  String get errorConnectorInUse;

  /// No description provided for @errorUnsupportedPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Нужно фото JPEG, PNG или WebP'**
  String get errorUnsupportedPhoto;

  /// No description provided for @menu.
  ///
  /// In ru, this message translates to:
  /// **'Меню'**
  String get menu;

  /// No description provided for @supportSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Обращения клиентов и партнёров · 24/7'**
  String get supportSubtitle;

  /// No description provided for @supportOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открытые'**
  String get supportOpen;

  /// No description provided for @supportClosed.
  ///
  /// In ru, this message translates to:
  /// **'Закрытые'**
  String get supportClosed;

  /// No description provided for @kpiSupportOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открытых обращений'**
  String get kpiSupportOpen;

  /// No description provided for @kpiSupportClosed.
  ///
  /// In ru, this message translates to:
  /// **'Закрыто обращений'**
  String get kpiSupportClosed;

  /// No description provided for @kpiSupportRating.
  ///
  /// In ru, this message translates to:
  /// **'Оценка поддержки'**
  String get kpiSupportRating;

  /// No description provided for @kpiSupportRated.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{По {count} отзыву} other{По {count} отзывам}}'**
  String kpiSupportRated(int count);

  /// No description provided for @kpiSupportNoRating.
  ///
  /// In ru, this message translates to:
  /// **'Оценок пока нет'**
  String get kpiSupportNoRating;

  /// No description provided for @searchTickets.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по телефону или имени'**
  String get searchTickets;

  /// No description provided for @topicCharging.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка'**
  String get topicCharging;

  /// No description provided for @topicPayment.
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get topicPayment;

  /// No description provided for @topicOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get topicOther;

  /// No description provided for @ticketOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыто'**
  String get ticketOpen;

  /// No description provided for @ticketClosed.
  ///
  /// In ru, this message translates to:
  /// **'Закрыто'**
  String get ticketClosed;

  /// No description provided for @ticketNoText.
  ///
  /// In ru, this message translates to:
  /// **'Без текста — только фото'**
  String get ticketNoText;

  /// No description provided for @ticketsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Обращений нет'**
  String get ticketsEmpty;

  /// No description provided for @ticketsEmptyText.
  ///
  /// In ru, this message translates to:
  /// **'Новые появятся здесь сами'**
  String get ticketsEmptyText;

  /// No description provided for @chatPick.
  ///
  /// In ru, this message translates to:
  /// **'Выберите обращение'**
  String get chatPick;

  /// No description provided for @chatPickText.
  ///
  /// In ru, this message translates to:
  /// **'Ответ придёт пользователю в приложение и push-уведомлением'**
  String get chatPickText;

  /// No description provided for @replyHint.
  ///
  /// In ru, this message translates to:
  /// **'Напишите ответ…'**
  String get replyHint;

  /// No description provided for @attachPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить фото'**
  String get attachPhoto;

  /// No description provided for @send.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get send;

  /// No description provided for @supportEdited.
  ///
  /// In ru, this message translates to:
  /// **'изменено'**
  String get supportEdited;

  /// No description provided for @supportDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение удалено'**
  String get supportDeleted;

  /// No description provided for @notSentRetry.
  ///
  /// In ru, this message translates to:
  /// **'Не отправлено · Повторить'**
  String get notSentRetry;

  /// No description provided for @userTyping.
  ///
  /// In ru, this message translates to:
  /// **'печатает…'**
  String get userTyping;

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In ru, this message translates to:
  /// **'Вчера'**
  String get yesterday;

  /// No description provided for @ticketDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали обращения'**
  String get ticketDetails;

  /// No description provided for @ticketCreated.
  ///
  /// In ru, this message translates to:
  /// **'{number} · создано {time}'**
  String ticketCreated(String number, String time);

  /// No description provided for @detailStatus.
  ///
  /// In ru, this message translates to:
  /// **'Статус'**
  String get detailStatus;

  /// No description provided for @detailTopic.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get detailTopic;

  /// No description provided for @detailSession.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка'**
  String get detailSession;

  /// No description provided for @detailLast.
  ///
  /// In ru, this message translates to:
  /// **'Последнее сообщение'**
  String get detailLast;

  /// No description provided for @detailRating.
  ///
  /// In ru, this message translates to:
  /// **'Оценка'**
  String get detailRating;

  /// No description provided for @detailNoRating.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get detailNoRating;

  /// No description provided for @detailAuthor.
  ///
  /// In ru, this message translates to:
  /// **'Автор'**
  String get detailAuthor;

  /// No description provided for @openUserCard.
  ///
  /// In ru, this message translates to:
  /// **'Открыть карточку'**
  String get openUserCard;

  /// No description provided for @closeTicket.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть обращение'**
  String get closeTicket;

  /// No description provided for @closeTicketTitle.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть обращение {number}?'**
  String closeTicketTitle(String number);

  /// No description provided for @closeTicketText.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь увидит «Диалог завершён» и сможет оценить ответ. Писать в это обращение больше нельзя.'**
  String get closeTicketText;

  /// No description provided for @ticketClosedAt.
  ///
  /// In ru, this message translates to:
  /// **'Обращение закрыто {time}'**
  String ticketClosedAt(String time);

  /// No description provided for @agoNow.
  ///
  /// In ru, this message translates to:
  /// **'сейчас'**
  String get agoNow;

  /// No description provided for @agoMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{count} мин'**
  String agoMinutes(int count);

  /// No description provided for @agoHours.
  ///
  /// In ru, this message translates to:
  /// **'{count} ч'**
  String agoHours(int count);

  /// No description provided for @ticketDetailsTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Детали обращения'**
  String get ticketDetailsTooltip;

  /// No description provided for @settingsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Тарифы станций и журнал действий'**
  String get settingsSubtitle;

  /// No description provided for @settingsTariffs.
  ///
  /// In ru, this message translates to:
  /// **'Тарифы'**
  String get settingsTariffs;

  /// No description provided for @settingsAudit.
  ///
  /// In ru, this message translates to:
  /// **'Журнал действий'**
  String get settingsAudit;

  /// No description provided for @tariffsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тарифы станций'**
  String get tariffsTitle;

  /// No description provided for @tariffsText.
  ///
  /// In ru, this message translates to:
  /// **'Цена за кВт·ч у каждой станции. Плату за простой меняют в форме станции.'**
  String get tariffsText;

  /// No description provided for @tariffsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Станций пока нет'**
  String get tariffsEmpty;

  /// No description provided for @changePrice.
  ///
  /// In ru, this message translates to:
  /// **'Изменить цену ({count})'**
  String changePrice(int count);

  /// No description provided for @colIdleFee.
  ///
  /// In ru, this message translates to:
  /// **'Простой'**
  String get colIdleFee;

  /// No description provided for @idlePerMinute.
  ///
  /// In ru, this message translates to:
  /// **'{price}/мин'**
  String idlePerMinute(String price);

  /// No description provided for @selectAll.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать все'**
  String get selectAll;

  /// No description provided for @priceHistory.
  ///
  /// In ru, this message translates to:
  /// **'История цены'**
  String get priceHistory;

  /// No description provided for @priceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая цена'**
  String get priceTitle;

  /// No description provided for @priceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Цена за кВт·ч, ₸'**
  String get priceLabel;

  /// No description provided for @priceHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, 19,50'**
  String get priceHint;

  /// No description provided for @priceNote.
  ///
  /// In ru, this message translates to:
  /// **'Идущие зарядки досчитаются по цене на момент старта. Плата за простой не изменится.'**
  String get priceNote;

  /// No description provided for @apply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get apply;

  /// No description provided for @priceChanged.
  ///
  /// In ru, this message translates to:
  /// **'Цена изменена'**
  String get priceChanged;

  /// No description provided for @auditAction.
  ///
  /// In ru, this message translates to:
  /// **'{key, select, station_create{Станция добавлена} station_update{Станция изменена} station_tariff{Цена изменена} station_reset{Перезагрузка} station_photo_add{Фото добавлено} station_photo_remove{Фото удалено} connector_unlock{Коннектор разблокирован} user_create{Пользователь добавлен} user_update{Пользователь изменён} user_delete{Пользователь удалён} partner_profile{Реквизиты изменены} document_add{Документ добавлен} document_delete{Документ удалён} opex_add{Расход добавлен} opex_delete{Расход удалён} month_close{Месяц закрыт} payout_record{Выплата записана} refund_create{Возврат на баланс} other{{action}}}'**
  String auditAction(String key, String action);

  /// No description provided for @auditGroup.
  ///
  /// In ru, this message translates to:
  /// **'{group, select, station{Станции} connector{Коннекторы} user{Пользователи} partner{Партнёры} document{Документы} opex{Расходы} month{Закрытие месяца} payout{Выплаты} refund{Возвраты} other{{group}}}'**
  String auditGroup(String group);

  /// No description provided for @colAction.
  ///
  /// In ru, this message translates to:
  /// **'Действие'**
  String get colAction;

  /// No description provided for @colWho.
  ///
  /// In ru, this message translates to:
  /// **'Кто'**
  String get colWho;

  /// No description provided for @colWhat.
  ///
  /// In ru, this message translates to:
  /// **'Что'**
  String get colWhat;

  /// No description provided for @colChanges.
  ///
  /// In ru, this message translates to:
  /// **'Изменения'**
  String get colChanges;

  /// No description provided for @auditAllDays.
  ///
  /// In ru, this message translates to:
  /// **'Все дни'**
  String get auditAllDays;

  /// No description provided for @auditDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Удалён'**
  String get auditDeleted;

  /// No description provided for @auditEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Записей нет'**
  String get auditEmpty;

  /// No description provided for @auditEmptyText.
  ///
  /// In ru, this message translates to:
  /// **'Измените или сбросьте фильтры'**
  String get auditEmptyText;

  /// No description provided for @auditOnlyThis.
  ///
  /// In ru, this message translates to:
  /// **'Показать только это'**
  String get auditOnlyThis;

  /// No description provided for @clearFilter.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить фильтр'**
  String get clearFilter;

  /// No description provided for @partnerCabinet.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет партнёра'**
  String get partnerCabinet;

  /// No description provided for @cabinetNote.
  ///
  /// In ru, this message translates to:
  /// **'Так кабинет видит партнёр: только свои станции, доход и выплаты. Цифры периода предварительные, доля считается при закрытии месяца.'**
  String get cabinetNote;

  /// No description provided for @backToUser.
  ///
  /// In ru, this message translates to:
  /// **'К карточке'**
  String get backToUser;

  /// No description provided for @cabinetOnline.
  ///
  /// In ru, this message translates to:
  /// **'{count} онлайн'**
  String cabinetOnline(int count);

  /// No description provided for @cabinetShare.
  ///
  /// In ru, this message translates to:
  /// **'Доля за {month}'**
  String cabinetShare(String month);

  /// No description provided for @cabinetNoShare.
  ///
  /// In ru, this message translates to:
  /// **'Месяцы ещё не закрыты'**
  String get cabinetNoShare;

  /// No description provided for @cabinetStations.
  ///
  /// In ru, this message translates to:
  /// **'Станции партнёра'**
  String get cabinetStations;

  /// No description provided for @cabinetNoStations.
  ///
  /// In ru, this message translates to:
  /// **'У партнёра нет станций'**
  String get cabinetNoStations;

  /// No description provided for @stationChargesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сессии зарядки'**
  String get stationChargesTitle;

  /// No description provided for @stationChargesText.
  ///
  /// In ru, this message translates to:
  /// **'Время заряда и оплата по каждой сессии'**
  String get stationChargesText;

  /// No description provided for @colStart.
  ///
  /// In ru, this message translates to:
  /// **'Начало'**
  String get colStart;

  /// No description provided for @colEnd.
  ///
  /// In ru, this message translates to:
  /// **'Окончание'**
  String get colEnd;

  /// No description provided for @colClient.
  ///
  /// In ru, this message translates to:
  /// **'Клиент'**
  String get colClient;

  /// No description provided for @clientDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт удалён'**
  String get clientDeleted;

  /// No description provided for @exportExcel.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт в Excel'**
  String get exportExcel;

  /// No description provided for @camerasSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Видеонаблюдение на станциях'**
  String get camerasSubtitle;

  /// No description provided for @camerasCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} камера} few{{count} камеры} other{{count} камер}}'**
  String camerasCount(int count);

  /// No description provided for @restartCameras.
  ///
  /// In ru, this message translates to:
  /// **'Перезагрузить камеры'**
  String get restartCameras;

  /// No description provided for @videoConnecting.
  ///
  /// In ru, this message translates to:
  /// **'Подключение…'**
  String get videoConnecting;

  /// No description provided for @videoNoSignal.
  ///
  /// In ru, this message translates to:
  /// **'Нет сигнала'**
  String get videoNoSignal;

  /// No description provided for @videoFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подключиться'**
  String get videoFailed;

  /// No description provided for @videoReconnect.
  ///
  /// In ru, this message translates to:
  /// **'Переподключить'**
  String get videoReconnect;

  /// No description provided for @camerasEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Камеры ещё не подключены'**
  String get camerasEmptyTitle;

  /// No description provided for @camerasEmptyText.
  ///
  /// In ru, this message translates to:
  /// **'Они появятся здесь, когда к станциям подключат видеорегистраторы'**
  String get camerasEmptyText;

  /// No description provided for @allCameras.
  ///
  /// In ru, this message translates to:
  /// **'Все камеры'**
  String get allCameras;

  /// No description provided for @stationCameras.
  ///
  /// In ru, this message translates to:
  /// **'Камеры станции · {count}'**
  String stationCameras(int count);

  /// No description provided for @cameraNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Камера не найдена'**
  String get cameraNotFound;

  /// No description provided for @openFullScreen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть на весь экран'**
  String get openFullScreen;

  /// No description provided for @refundAction.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть на баланс'**
  String get refundAction;

  /// No description provided for @refundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Возврат на баланс'**
  String get refundTitle;

  /// No description provided for @refundSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка {date} · {cost}'**
  String refundSubtitle(String date, String cost);

  /// No description provided for @refundAmount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма возврата'**
  String get refundAmount;

  /// No description provided for @refundTooMuch.
  ///
  /// In ru, this message translates to:
  /// **'Не больше {amount}: столько осталось вернуть'**
  String refundTooMuch(String amount);

  /// No description provided for @refundReason.
  ///
  /// In ru, this message translates to:
  /// **'Причина'**
  String get refundReason;

  /// No description provided for @refundReasonHint.
  ///
  /// In ru, this message translates to:
  /// **'Видна в журнале аудита'**
  String get refundReasonHint;

  /// No description provided for @refundSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть'**
  String get refundSubmit;

  /// No description provided for @refundConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть деньги?'**
  String get refundConfirmTitle;

  /// No description provided for @refundConfirmText.
  ///
  /// In ru, this message translates to:
  /// **'{amount} уйдут на баланс клиента и уменьшат выручку станции. Отменить возврат нельзя.'**
  String refundConfirmText(String amount);

  /// No description provided for @refundDone.
  ///
  /// In ru, this message translates to:
  /// **'Вернули {amount} на баланс клиента'**
  String refundDone(String amount);

  /// No description provided for @refundedAmount.
  ///
  /// In ru, this message translates to:
  /// **'вернули {amount}'**
  String refundedAmount(String amount);

  /// No description provided for @errorRefundExceedsCost.
  ///
  /// In ru, this message translates to:
  /// **'Столько не вернуть: за эту зарядку уже вернули часть. Обновите страницу'**
  String get errorRefundExceedsCost;

  /// No description provided for @errorSessionNotRefundable.
  ///
  /// In ru, this message translates to:
  /// **'Эту зарядку нельзя вернуть: она ещё не оплачена или аккаунт удалён'**
  String get errorSessionNotRefundable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
