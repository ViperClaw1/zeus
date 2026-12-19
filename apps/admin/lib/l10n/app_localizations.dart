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
