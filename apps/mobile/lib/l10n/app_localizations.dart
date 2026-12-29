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
  /// **'ZEUS'**
  String get appTitle;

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

  /// No description provided for @offlineBanner.
  ///
  /// In ru, this message translates to:
  /// **'Нет интернета. Данные могут быть устаревшими'**
  String get offlineBanner;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @next.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get next;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @onboardingSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get onboardingSkip;

  /// No description provided for @onboardingStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get onboardingStart;

  /// No description provided for @onboarding1Title.
  ///
  /// In ru, this message translates to:
  /// **'Энергия\nдля движения'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Text.
  ///
  /// In ru, this message translates to:
  /// **'Современные зарядные станции\nдля вашего электромобиля.'**
  String get onboarding1Text;

  /// No description provided for @onboarding2Title.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка\nвсегда рядом'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Text.
  ///
  /// In ru, this message translates to:
  /// **'Тысячи зарядных станций ZEUS ENERGY\nв городах, на трассах и в ключевых\nлокациях.'**
  String get onboarding2Text;

  /// No description provided for @onboarding3Title.
  ///
  /// In ru, this message translates to:
  /// **'Всё под\nконтролем'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Text.
  ///
  /// In ru, this message translates to:
  /// **'Следите за зарядом, временем\nи стоимостью в реальном времени.'**
  String get onboarding3Text;

  /// No description provided for @onboardingDemoStation.
  ///
  /// In ru, this message translates to:
  /// **'Зарядная станция'**
  String get onboardingDemoStation;

  /// No description provided for @onboardingDemoRoute.
  ///
  /// In ru, this message translates to:
  /// **'3.2 км · 8 мин'**
  String get onboardingDemoRoute;

  /// No description provided for @onboardingDemoName.
  ///
  /// In ru, this message translates to:
  /// **'ZEUS Energy'**
  String get onboardingDemoName;

  /// No description provided for @onboardingDemoPlace.
  ///
  /// In ru, this message translates to:
  /// **'ТЦ Европейский'**
  String get onboardingDemoPlace;

  /// No description provided for @onboardingDemoDistance.
  ///
  /// In ru, this message translates to:
  /// **'2.8 км'**
  String get onboardingDemoDistance;

  /// No description provided for @onboardingDemoCost.
  ///
  /// In ru, this message translates to:
  /// **'50 ₸'**
  String get onboardingDemoCost;

  /// No description provided for @pinLabel.
  ///
  /// In ru, this message translates to:
  /// **'{free}/{total} • {kw} кВт'**
  String pinLabel(int free, int total, int kw);

  /// No description provided for @minutes.
  ///
  /// In ru, this message translates to:
  /// **'{m} мин'**
  String minutes(int m);

  /// No description provided for @charging.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка'**
  String get charging;

  /// No description provided for @power.
  ///
  /// In ru, this message translates to:
  /// **'Мощность'**
  String get power;

  /// No description provided for @time.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get time;

  /// No description provided for @cost.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость'**
  String get cost;

  /// No description provided for @stationFree.
  ///
  /// In ru, this message translates to:
  /// **'Свободна'**
  String get stationFree;

  /// No description provided for @phoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер телефона'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправим Вам код для подтверждения'**
  String get phoneSubtitle;

  /// No description provided for @termsPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Я согласен с '**
  String get termsPrefix;

  /// No description provided for @termsLink.
  ///
  /// In ru, this message translates to:
  /// **'условиями использования'**
  String get termsLink;

  /// No description provided for @termsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get termsTitle;

  /// No description provided for @privacyPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get privacyPolicy;

  /// No description provided for @comingSoon.
  ///
  /// In ru, this message translates to:
  /// **'Coming soon...'**
  String get comingSoon;

  /// No description provided for @codeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите код подтверждения'**
  String get codeTitle;

  /// No description provided for @codeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен на номер {phone}'**
  String codeSubtitle(String phone);

  /// No description provided for @changeNumber.
  ///
  /// In ru, this message translates to:
  /// **'Изменить номер'**
  String get changeNumber;

  /// No description provided for @resendIn.
  ///
  /// In ru, this message translates to:
  /// **'Повторная отправка смс через {seconds} сек'**
  String resendIn(int seconds);

  /// No description provided for @secondsShort.
  ///
  /// In ru, this message translates to:
  /// **'{seconds} сек'**
  String secondsShort(int seconds);

  /// No description provided for @noCode.
  ///
  /// In ru, this message translates to:
  /// **'Не получили код?'**
  String get noCode;

  /// No description provided for @resend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить повторно'**
  String get resend;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Код введен неверно'**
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

  /// No description provided for @errorForbidden.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа'**
  String get errorForbidden;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @topUp.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить'**
  String get topUp;

  /// No description provided for @scanQr.
  ///
  /// In ru, this message translates to:
  /// **'Сканировать QR'**
  String get scanQr;

  /// No description provided for @powerKw.
  ///
  /// In ru, this message translates to:
  /// **'{kw} кВт'**
  String powerKw(int kw);

  /// No description provided for @nearestStation.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшая свободная станция'**
  String get nearestStation;

  /// No description provided for @nearestSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'{number} · {distance}'**
  String nearestSubtitle(String number, String distance);

  /// No description provided for @distanceM.
  ///
  /// In ru, this message translates to:
  /// **'{m} м'**
  String distanceM(int m);

  /// No description provided for @distanceKm.
  ///
  /// In ru, this message translates to:
  /// **'{km} км'**
  String distanceKm(String km);

  /// No description provided for @myLocation.
  ///
  /// In ru, this message translates to:
  /// **'Моё местоположение'**
  String get myLocation;

  /// No description provided for @pinBusy.
  ///
  /// In ru, this message translates to:
  /// **'{total}/{total} • занята'**
  String pinBusy(int total);

  /// No description provided for @stationsCaption.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{станция} few{станции} other{станций}}'**
  String stationsCaption(int n);

  /// No description provided for @openIn2gis.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в 2ГИС'**
  String get openIn2gis;

  /// No description provided for @mapUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Карта временно недоступна'**
  String get mapUnavailable;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @stationAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Доступна'**
  String get stationAvailable;

  /// No description provided for @stationBusy.
  ///
  /// In ru, this message translates to:
  /// **'Занята'**
  String get stationBusy;

  /// No description provided for @stationDown.
  ///
  /// In ru, this message translates to:
  /// **'Недоступна'**
  String get stationDown;

  /// No description provided for @connectorFree.
  ///
  /// In ru, this message translates to:
  /// **'Свободен'**
  String get connectorFree;

  /// No description provided for @connectorBusy.
  ///
  /// In ru, this message translates to:
  /// **'Занят'**
  String get connectorBusy;

  /// No description provided for @connectorUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Недоступен'**
  String get connectorUnavailable;

  /// No description provided for @perKwh.
  ///
  /// In ru, this message translates to:
  /// **'за 1 кВт·ч'**
  String get perKwh;

  /// No description provided for @buildRoute.
  ///
  /// In ru, this message translates to:
  /// **'Построить маршрут'**
  String get buildRoute;

  /// No description provided for @startCharging.
  ///
  /// In ru, this message translates to:
  /// **'Начать зарядку'**
  String get startCharging;

  /// No description provided for @pickConnector.
  ///
  /// In ru, this message translates to:
  /// **'Выберите коннектор'**
  String get pickConnector;

  /// No description provided for @stationUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Станция временно недоступна'**
  String get stationUnavailable;

  /// No description provided for @errorNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Станция не найдена'**
  String get errorNotFound;

  /// No description provided for @barrierOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть шлагбаум'**
  String get barrierOpen;

  /// No description provided for @barrierHint.
  ///
  /// In ru, this message translates to:
  /// **'Позвоните по номеру, чтобы открыть шлагбаум и проехать к станции.'**
  String get barrierHint;

  /// No description provided for @barrierNoPhoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get barrierNoPhoneTitle;

  /// No description provided for @barrierNoPhone.
  ///
  /// In ru, this message translates to:
  /// **'Номер будет добавлен позже'**
  String get barrierNoPhone;

  /// No description provided for @call.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get call;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @scanTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сканирование QR-кода'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на QR-код\nна зарядной станции'**
  String get scanHint;

  /// No description provided for @scanFrameHint.
  ///
  /// In ru, this message translates to:
  /// **'Поместите QR-код в рамку'**
  String get scanFrameHint;

  /// No description provided for @torch.
  ///
  /// In ru, this message translates to:
  /// **'Фонарик'**
  String get torch;

  /// No description provided for @gallery.
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get gallery;

  /// No description provided for @scanTrouble.
  ///
  /// In ru, this message translates to:
  /// **'Не получается отсканировать?'**
  String get scanTrouble;

  /// No description provided for @done.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @qrNotZeus.
  ///
  /// In ru, this message translates to:
  /// **'Это не QR-код станции ZEUS'**
  String get qrNotZeus;

  /// No description provided for @qrNotFound.
  ///
  /// In ru, this message translates to:
  /// **'На фото не найден QR-код'**
  String get qrNotFound;

  /// No description provided for @cameraDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к камере. Разрешите его в настройках, чтобы сканировать QR-код.'**
  String get cameraDenied;

  /// No description provided for @openSettings.
  ///
  /// In ru, this message translates to:
  /// **'Открыть настройки'**
  String get openSettings;

  /// No description provided for @cameraUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Камера недоступна'**
  String get cameraUnavailable;

  /// No description provided for @port.
  ///
  /// In ru, this message translates to:
  /// **'Порт #{n}'**
  String port(int n);

  /// No description provided for @errorInsufficientFunds.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно средств'**
  String get errorInsufficientFunds;

  /// No description provided for @insufficientFundsHint.
  ///
  /// In ru, this message translates to:
  /// **'Пополните баланс, чтобы начать зарядку.'**
  String get insufficientFundsHint;

  /// No description provided for @errorSessionActive.
  ///
  /// In ru, this message translates to:
  /// **'У вас уже идёт зарядка. Откройте её на главной.'**
  String get errorSessionActive;

  /// No description provided for @errorConnectorBusy.
  ///
  /// In ru, this message translates to:
  /// **'Разъём уже занят. Выберите другой.'**
  String get errorConnectorBusy;

  /// No description provided for @errorConnectorUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Разъём недоступен. Выберите другой.'**
  String get errorConnectorUnavailable;

  /// No description provided for @errorStationOffline.
  ///
  /// In ru, this message translates to:
  /// **'Станция недоступна. Попробуйте позже.'**
  String get errorStationOffline;

  /// No description provided for @errorValidation.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось начать. Проверьте данные и попробуйте снова.'**
  String get errorValidation;

  /// No description provided for @energyKwh.
  ///
  /// In ru, this message translates to:
  /// **'{v} кВт·ч'**
  String energyKwh(String v);

  /// No description provided for @energyReceived.
  ///
  /// In ru, this message translates to:
  /// **'Получено'**
  String get energyReceived;

  /// No description provided for @chargingTime.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get chargingTime;

  /// No description provided for @minutesValue.
  ///
  /// In ru, this message translates to:
  /// **'{n} мин'**
  String minutesValue(int n);

  /// No description provided for @gaugeBattery.
  ///
  /// In ru, this message translates to:
  /// **'Батарея'**
  String get gaugeBattery;

  /// No description provided for @gaugeSpent.
  ///
  /// In ru, this message translates to:
  /// **'Потрачено'**
  String get gaugeSpent;

  /// No description provided for @gaugeWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ждём данные'**
  String get gaugeWaiting;

  /// No description provided for @toHome.
  ///
  /// In ru, this message translates to:
  /// **'На главную'**
  String get toHome;

  /// No description provided for @cancelCharging.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get cancelCharging;

  /// No description provided for @stopCharging.
  ///
  /// In ru, this message translates to:
  /// **'Завершить сессию'**
  String get stopCharging;

  /// No description provided for @sessionStarting.
  ///
  /// In ru, this message translates to:
  /// **'Подключаемся к станции…'**
  String get sessionStarting;

  /// No description provided for @sessionCharging.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка идёт'**
  String get sessionCharging;

  /// No description provided for @sessionStopping.
  ///
  /// In ru, this message translates to:
  /// **'Завершаем зарядку…'**
  String get sessionStopping;

  /// No description provided for @sessionCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка завершена'**
  String get sessionCompleted;

  /// No description provided for @sessionCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка отменена'**
  String get sessionCancelled;

  /// No description provided for @sessionStationOffline.
  ///
  /// In ru, this message translates to:
  /// **'Станция потеряла связь, зарядка остановлена'**
  String get sessionStationOffline;

  /// No description provided for @sessionStationReset.
  ///
  /// In ru, this message translates to:
  /// **'Станция перезагрузилась, зарядка остановлена'**
  String get sessionStationReset;

  /// No description provided for @sessionNotStarted.
  ///
  /// In ru, this message translates to:
  /// **'Станция не начала зарядку'**
  String get sessionNotStarted;

  /// No description provided for @roleClient.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь'**
  String get roleClient;

  /// No description provided for @myCar.
  ///
  /// In ru, this message translates to:
  /// **'Мой автомобиль'**
  String get myCar;

  /// No description provided for @myCarSoon.
  ///
  /// In ru, this message translates to:
  /// **'Добавление автомобиля появится позже'**
  String get myCarSoon;

  /// No description provided for @balanceZeus.
  ///
  /// In ru, this message translates to:
  /// **'Баланс ZEUS'**
  String get balanceZeus;

  /// Static placeholder from the mockup (docs/design.md, question 17): no CO₂ data yet.
  ///
  /// In ru, this message translates to:
  /// **'96 кг CO₂'**
  String get ecoSaved;

  /// No description provided for @ecoSavedWith.
  ///
  /// In ru, this message translates to:
  /// **'сэкономлено с ZEUS ENERGY'**
  String get ecoSavedWith;

  /// No description provided for @ecoMotto.
  ///
  /// In ru, this message translates to:
  /// **'Чище город. Больше энергии для будущего.'**
  String get ecoMotto;

  /// No description provided for @support247.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка 24/7'**
  String get support247;

  /// No description provided for @supportHint.
  ///
  /// In ru, this message translates to:
  /// **'Поможем на любом этапе зарядки'**
  String get supportHint;

  /// No description provided for @startChat.
  ///
  /// In ru, this message translates to:
  /// **'Начать чат'**
  String get startChat;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @chargingHistory.
  ///
  /// In ru, this message translates to:
  /// **'История зарядок'**
  String get chargingHistory;

  /// No description provided for @aboutApp.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get aboutApp;

  /// No description provided for @appSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки приложения'**
  String get appSettings;

  /// No description provided for @appLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык приложения'**
  String get appLanguage;

  /// No description provided for @languageRu.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRu;

  /// No description provided for @languageKk.
  ///
  /// In ru, this message translates to:
  /// **'Қазақша'**
  String get languageKk;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт и история зарядок будут удалены без возможности восстановления.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteAccountConfirm;

  /// No description provided for @historyEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Зарядок пока нет'**
  String get historyEmpty;

  /// No description provided for @station.
  ///
  /// In ru, this message translates to:
  /// **'Станция'**
  String get station;

  /// No description provided for @receipt.
  ///
  /// In ru, this message translates to:
  /// **'Чек'**
  String get receipt;

  /// No description provided for @errorBalanceNotZero.
  ///
  /// In ru, this message translates to:
  /// **'На балансе есть деньги. Чтобы удалить аккаунт, обратитесь в поддержку.'**
  String get errorBalanceNotZero;

  /// No description provided for @summaryMotto.
  ///
  /// In ru, this message translates to:
  /// **'Хорошей дороги. До новой энергии!'**
  String get summaryMotto;

  /// No description provided for @summaryEnergy.
  ///
  /// In ru, this message translates to:
  /// **'Получено энергии'**
  String get summaryEnergy;

  /// No description provided for @summaryTime.
  ///
  /// In ru, this message translates to:
  /// **'Время зарядки'**
  String get summaryTime;

  /// No description provided for @summaryPayment.
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get summaryPayment;

  /// No description provided for @summaryWallet.
  ///
  /// In ru, this message translates to:
  /// **'Кошелёк'**
  String get summaryWallet;

  /// No description provided for @summaryTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get summaryTotal;

  /// No description provided for @receiptPdf.
  ///
  /// In ru, this message translates to:
  /// **'Скачать чек PDF'**
  String get receiptPdf;

  /// No description provided for @receiptPending.
  ///
  /// In ru, this message translates to:
  /// **'Чек формируется'**
  String get receiptPending;

  /// No description provided for @receiptLater.
  ///
  /// In ru, this message translates to:
  /// **'Чек появится в истории зарядок'**
  String get receiptLater;

  /// No description provided for @lowBalanceStopped.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка остановлена: на балансе осталось около 100 ₸. Пополните его, чтобы заряжать дальше.'**
  String get lowBalanceStopped;

  /// No description provided for @openSession.
  ///
  /// In ru, this message translates to:
  /// **'Открыть экран зарядки'**
  String get openSession;

  /// No description provided for @wallet.
  ///
  /// In ru, this message translates to:
  /// **'Кошелёк'**
  String get wallet;

  /// No description provided for @walletOperations.
  ///
  /// In ru, this message translates to:
  /// **'Операции'**
  String get walletOperations;

  /// No description provided for @walletEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Операций пока нет'**
  String get walletEmpty;

  /// No description provided for @opTopup.
  ///
  /// In ru, this message translates to:
  /// **'Пополнение'**
  String get opTopup;

  /// No description provided for @opTopupKaspi.
  ///
  /// In ru, this message translates to:
  /// **'Пополнение · Kaspi'**
  String get opTopupKaspi;

  /// No description provided for @opTopupCard.
  ///
  /// In ru, this message translates to:
  /// **'Пополнение картой'**
  String get opTopupCard;

  /// No description provided for @opCharging.
  ///
  /// In ru, this message translates to:
  /// **'Зарядка'**
  String get opCharging;

  /// No description provided for @opRefund.
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get opRefund;

  /// No description provided for @opAdjustment.
  ///
  /// In ru, this message translates to:
  /// **'Корректировка'**
  String get opAdjustment;

  /// No description provided for @errorStorageUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Файлы временно недоступны. Попробуйте позже.'**
  String get errorStorageUnavailable;

  /// No description provided for @topupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить баланс'**
  String get topupTitle;

  /// No description provided for @topupCurrentBalance.
  ///
  /// In ru, this message translates to:
  /// **'Текущий баланс'**
  String get topupCurrentBalance;

  /// No description provided for @topupAmountHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите сумму'**
  String get topupAmountHint;

  /// No description provided for @topupAmountRange.
  ///
  /// In ru, this message translates to:
  /// **'Сумма от {min} до {max}'**
  String topupAmountRange(String min, String max);

  /// No description provided for @topupChooseMethod.
  ///
  /// In ru, this message translates to:
  /// **'Выберите способ оплаты'**
  String get topupChooseMethod;

  /// No description provided for @topupAddMethod.
  ///
  /// In ru, this message translates to:
  /// **'Добавить способ оплаты'**
  String get topupAddMethod;

  /// No description provided for @topupNoCards.
  ///
  /// In ru, this message translates to:
  /// **'Сохранённых карт пока нет: оплатите новой картой, и она появится здесь'**
  String get topupNoCards;

  /// No description provided for @topupDone.
  ///
  /// In ru, this message translates to:
  /// **'Баланс пополнен на {amount}'**
  String topupDone(String amount);

  /// No description provided for @topupDeclined.
  ///
  /// In ru, this message translates to:
  /// **'Банк отклонил платёж. Попробуйте другую карту.'**
  String get topupDeclined;

  /// No description provided for @topupPending.
  ///
  /// In ru, this message translates to:
  /// **'Банк ещё не ответил. Проверьте баланс через пару минут.'**
  String get topupPending;

  /// No description provided for @cardOther.
  ///
  /// In ru, this message translates to:
  /// **'Карта'**
  String get cardOther;

  /// No description provided for @errorPaymentsUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Оплата картой временно недоступна. Попробуйте позже.'**
  String get errorPaymentsUnavailable;

  /// No description provided for @errorCardNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Эта карта больше не сохранена. Выберите другую.'**
  String get errorCardNotFound;

  /// No description provided for @partnerTabHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get partnerTabHome;

  /// No description provided for @partnerTabStations.
  ///
  /// In ru, this message translates to:
  /// **'Станции'**
  String get partnerTabStations;

  /// No description provided for @partnerTabFinance.
  ///
  /// In ru, this message translates to:
  /// **'Финансы'**
  String get partnerTabFinance;

  /// No description provided for @partnerRole.
  ///
  /// In ru, this message translates to:
  /// **'Партнёр'**
  String get partnerRole;

  /// No description provided for @partnerGreeting.
  ///
  /// In ru, this message translates to:
  /// **'Добрый день, {name}'**
  String partnerGreeting(String name);

  /// No description provided for @partnerStations.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{{n} станция} few{{n} станции} other{{n} станций}}'**
  String partnerStations(int n);

  /// No description provided for @partnerShareFor.
  ///
  /// In ru, this message translates to:
  /// **'Ваша доля за {month}'**
  String partnerShareFor(String month);

  /// No description provided for @partnerShareLater.
  ///
  /// In ru, this message translates to:
  /// **'Доля появится после закрытия первого месяца'**
  String get partnerShareLater;

  /// No description provided for @partnerDetails.
  ///
  /// In ru, this message translates to:
  /// **'Подробнее'**
  String get partnerDetails;

  /// No description provided for @partnerOwed.
  ///
  /// In ru, this message translates to:
  /// **'К выплате'**
  String get partnerOwed;

  /// No description provided for @partnerIncome.
  ///
  /// In ru, this message translates to:
  /// **'Доход'**
  String get partnerIncome;

  /// No description provided for @partnerPeriod.
  ///
  /// In ru, this message translates to:
  /// **'{p, select, day{День} week{Неделя} month{Месяц} year{Год} other{}}'**
  String partnerPeriod(String p);

  /// No description provided for @partnerKwh.
  ///
  /// In ru, this message translates to:
  /// **'кВт·ч'**
  String get partnerKwh;

  /// No description provided for @partnerSessionsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сессии'**
  String get partnerSessionsLabel;

  /// No description provided for @partnerRevenue.
  ///
  /// In ru, this message translates to:
  /// **'Выручка'**
  String get partnerRevenue;

  /// No description provided for @partnerAttention.
  ///
  /// In ru, this message translates to:
  /// **'Требуют внимания'**
  String get partnerAttention;

  /// No description provided for @partnerStationLost.
  ///
  /// In ru, this message translates to:
  /// **'{number} не на связи'**
  String partnerStationLost(String number);

  /// No description provided for @partnerMyStations.
  ///
  /// In ru, this message translates to:
  /// **'Мои станции'**
  String get partnerMyStations;

  /// No description provided for @partnerAllCount.
  ///
  /// In ru, this message translates to:
  /// **'Все {n}'**
  String partnerAllCount(int n);

  /// No description provided for @partnerAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get partnerAll;

  /// No description provided for @partnerNoStations.
  ///
  /// In ru, this message translates to:
  /// **'Станций пока нет'**
  String get partnerNoStations;

  /// No description provided for @partnerNothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не нашлось'**
  String get partnerNothingFound;

  /// No description provided for @partnerSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Номер или адрес'**
  String get partnerSearchHint;

  /// No description provided for @partnerAllStations.
  ///
  /// In ru, this message translates to:
  /// **'Всего'**
  String get partnerAllStations;

  /// No description provided for @partnerOnline.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн'**
  String get partnerOnline;

  /// No description provided for @partnerOffline.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн'**
  String get partnerOffline;

  /// No description provided for @partnerDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Отключена'**
  String get partnerDisabled;

  /// No description provided for @partnerStationCharging.
  ///
  /// In ru, this message translates to:
  /// **'Заряжает'**
  String get partnerStationCharging;

  /// No description provided for @partnerFaulted.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get partnerFaulted;

  /// No description provided for @partnerToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get partnerToday;

  /// No description provided for @partnerYesterday.
  ///
  /// In ru, this message translates to:
  /// **'Вчера'**
  String get partnerYesterday;

  /// No description provided for @partnerConnectors.
  ///
  /// In ru, this message translates to:
  /// **'Коннекторы'**
  String get partnerConnectors;

  /// No description provided for @partnerNoLink.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи'**
  String get partnerNoLink;

  /// No description provided for @partnerNoLinkHint.
  ///
  /// In ru, this message translates to:
  /// **'Начать новую зарядку нельзя, пока связь не восстановится'**
  String get partnerNoLinkHint;

  /// No description provided for @partnerFree.
  ///
  /// In ru, this message translates to:
  /// **'{n} свободно'**
  String partnerFree(int n);

  /// No description provided for @partnerCharging.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{{n} заряжает} other{{n} заряжают}}'**
  String partnerCharging(int n);

  /// No description provided for @partnerChargeTime.
  ///
  /// In ru, this message translates to:
  /// **'Заряд'**
  String get partnerChargeTime;

  /// No description provided for @partnerHours.
  ///
  /// In ru, this message translates to:
  /// **'{n} ч'**
  String partnerHours(int n);

  /// No description provided for @partnerAverageSession.
  ///
  /// In ru, this message translates to:
  /// **'Средняя сессия'**
  String get partnerAverageSession;

  /// No description provided for @partnerTariff.
  ///
  /// In ru, this message translates to:
  /// **'Тариф'**
  String get partnerTariff;

  /// No description provided for @partnerPricePerKwh.
  ///
  /// In ru, this message translates to:
  /// **'{price} / кВт·ч'**
  String partnerPricePerKwh(String price);

  /// No description provided for @partnerRecentSessions.
  ///
  /// In ru, this message translates to:
  /// **'Последние сессии'**
  String get partnerRecentSessions;

  /// No description provided for @partnerNoSessions.
  ///
  /// In ru, this message translates to:
  /// **'Зарядок пока нет'**
  String get partnerNoSessions;

  /// No description provided for @partnerSessionActive.
  ///
  /// In ru, this message translates to:
  /// **'идёт'**
  String get partnerSessionActive;

  /// No description provided for @partnerSessionEmpty.
  ///
  /// In ru, this message translates to:
  /// **'без зарядки'**
  String get partnerSessionEmpty;

  /// No description provided for @partnerPort.
  ///
  /// In ru, this message translates to:
  /// **'порт {n}'**
  String partnerPort(int n);

  /// No description provided for @partnerStationStats.
  ///
  /// In ru, this message translates to:
  /// **'Статистика станции'**
  String get partnerStationStats;

  /// No description provided for @partnerReset.
  ///
  /// In ru, this message translates to:
  /// **'Перезагрузить станцию'**
  String get partnerReset;

  /// No description provided for @partnerWriteSupport.
  ///
  /// In ru, this message translates to:
  /// **'Написать в поддержку'**
  String get partnerWriteSupport;

  /// No description provided for @partnerResetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Перезагрузить {number}?'**
  String partnerResetTitle(String number);

  /// No description provided for @partnerResetText.
  ///
  /// In ru, this message translates to:
  /// **'Станция будет недоступна 1–2 минуты.'**
  String get partnerResetText;

  /// No description provided for @partnerResetCharging.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Сейчас идёт {n} зарядка — она завершится, клиент получит чек.} few{Сейчас идут {n} зарядки — они завершатся, клиенты получат чеки.} other{Сейчас идут {n} зарядок — они завершатся, клиенты получат чеки.}}'**
  String partnerResetCharging(int n);

  /// No description provided for @partnerResetYes.
  ///
  /// In ru, this message translates to:
  /// **'Да, перезагрузить'**
  String get partnerResetYes;

  /// No description provided for @partnerResetSureTitle.
  ///
  /// In ru, this message translates to:
  /// **'Точно перезагрузить?'**
  String get partnerResetSureTitle;

  /// No description provided for @partnerResetSureText.
  ///
  /// In ru, this message translates to:
  /// **'Отменить команду для {number} будет нельзя.'**
  String partnerResetSureText(String number);

  /// No description provided for @partnerResetSureCharging.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Зарядка {n} клиента прервётся. Отменить команду будет нельзя.} other{Зарядка {n} клиентов прервётся. Отменить команду будет нельзя.}}'**
  String partnerResetSureCharging(int n);

  /// No description provided for @partnerResetNow.
  ///
  /// In ru, this message translates to:
  /// **'Перезагрузить сейчас'**
  String get partnerResetNow;

  /// No description provided for @partnerResetRunning.
  ///
  /// In ru, this message translates to:
  /// **'Отправляем команду…'**
  String get partnerResetRunning;

  /// No description provided for @partnerResetWait.
  ///
  /// In ru, this message translates to:
  /// **'Ждём ответа станции, обычно это до 30 секунд.'**
  String get partnerResetWait;

  /// No description provided for @partnerResetDone.
  ///
  /// In ru, this message translates to:
  /// **'Станция перезагружается'**
  String get partnerResetDone;

  /// No description provided for @partnerResetDoneText.
  ///
  /// In ru, this message translates to:
  /// **'{number} приняла команду и вернётся на связь через 1–2 минуты.'**
  String partnerResetDoneText(String number);

  /// No description provided for @partnerResetNotDone.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось перезагрузить'**
  String get partnerResetNotDone;

  /// No description provided for @partnerResetRejected.
  ///
  /// In ru, this message translates to:
  /// **'Станция отказалась выполнить команду. Попробуйте позже или напишите в поддержку.'**
  String get partnerResetRejected;

  /// No description provided for @partnerResetFailed.
  ///
  /// In ru, this message translates to:
  /// **'Станция не ответила. Попробуйте позже.'**
  String get partnerResetFailed;

  /// No description provided for @partnerBackToStation.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться к станции'**
  String get partnerBackToStation;

  /// No description provided for @partnerStats.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get partnerStats;

  /// No description provided for @partnerConsumption.
  ///
  /// In ru, this message translates to:
  /// **'{unit, select, hour{Потребление по часам} day{Потребление по дням} month{Потребление по месяцам} other{}}'**
  String partnerConsumption(String unit);

  /// No description provided for @partnerByConnector.
  ///
  /// In ru, this message translates to:
  /// **'По коннекторам'**
  String get partnerByConnector;

  /// No description provided for @partnerSessionsCount.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{{n} сессия} few{{n} сессии} other{{n} сессий}}'**
  String partnerSessionsCount(int n);

  /// No description provided for @partnerLoad.
  ///
  /// In ru, this message translates to:
  /// **'Загруженность'**
  String get partnerLoad;

  /// No description provided for @partnerPeak.
  ///
  /// In ru, this message translates to:
  /// **'{unit, select, hour{Пиковый час} day{Пиковый день} month{Пиковый месяц} other{}}'**
  String partnerPeak(String unit);

  /// No description provided for @partnerQuiet.
  ///
  /// In ru, this message translates to:
  /// **'Самое тихое время'**
  String get partnerQuiet;

  /// No description provided for @partnerCurrentMonth.
  ///
  /// In ru, this message translates to:
  /// **'За {month}, предварительно'**
  String partnerCurrentMonth(String month);

  /// No description provided for @partnerAccruals.
  ///
  /// In ru, this message translates to:
  /// **'Начисления'**
  String get partnerAccruals;

  /// No description provided for @partnerMonthHint.
  ///
  /// In ru, this message translates to:
  /// **'Выручка {revenue} · расходы {opex}'**
  String partnerMonthHint(String revenue, String opex);

  /// No description provided for @partnerShareBase.
  ///
  /// In ru, this message translates to:
  /// **'База для доли'**
  String get partnerShareBase;

  /// No description provided for @partnerShareRate.
  ///
  /// In ru, this message translates to:
  /// **'доля {rate}'**
  String partnerShareRate(String rate);

  /// No description provided for @partnerPaid.
  ///
  /// In ru, this message translates to:
  /// **'Выплачено'**
  String get partnerPaid;

  /// No description provided for @partnerPaidTotal.
  ///
  /// In ru, this message translates to:
  /// **'Выплачено {amount}'**
  String partnerPaidTotal(String amount);

  /// No description provided for @partnerAccruedTotal.
  ///
  /// In ru, this message translates to:
  /// **'Начислено {amount}'**
  String partnerAccruedTotal(String amount);

  /// No description provided for @partnerPayouts.
  ///
  /// In ru, this message translates to:
  /// **'Выплаты'**
  String get partnerPayouts;

  /// No description provided for @partnerNoPayouts.
  ///
  /// In ru, this message translates to:
  /// **'Выплат пока нет'**
  String get partnerNoPayouts;

  /// No description provided for @partnerPaymentOrder.
  ///
  /// In ru, this message translates to:
  /// **'Платёжное поручение № {number}'**
  String partnerPaymentOrder(String number);

  /// No description provided for @partnerDocuments.
  ///
  /// In ru, this message translates to:
  /// **'Документы'**
  String get partnerDocuments;

  /// No description provided for @partnerReport.
  ///
  /// In ru, this message translates to:
  /// **'Отчёт Excel'**
  String get partnerReport;

  /// No description provided for @partnerReportHint.
  ///
  /// In ru, this message translates to:
  /// **'Сессии, расходы и доля за любой период'**
  String get partnerReportHint;

  /// No description provided for @partnerReportAllStations.
  ///
  /// In ru, this message translates to:
  /// **'Все станции'**
  String get partnerReportAllStations;

  /// No description provided for @partnerReportPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Период'**
  String get partnerReportPeriod;

  /// No description provided for @partnerReportTooLong.
  ///
  /// In ru, this message translates to:
  /// **'Выберите период не длиннее 366 дней'**
  String get partnerReportTooLong;

  /// No description provided for @partnerReportContents.
  ///
  /// In ru, this message translates to:
  /// **'В файле все сессии периода, расходы и доля за закрытые месяцы.'**
  String get partnerReportContents;

  /// No description provided for @partnerReportBuild.
  ///
  /// In ru, this message translates to:
  /// **'Сформировать отчёт'**
  String get partnerReportBuild;

  /// No description provided for @partnerCompany.
  ///
  /// In ru, this message translates to:
  /// **'Компания и реквизиты'**
  String get partnerCompany;

  /// No description provided for @partnerCompanyHint.
  ///
  /// In ru, this message translates to:
  /// **'БИН, счёт для выплат'**
  String get partnerCompanyHint;

  /// No description provided for @partnerContract.
  ///
  /// In ru, this message translates to:
  /// **'Договор и условия'**
  String get partnerContract;

  /// No description provided for @partnerContractHint.
  ///
  /// In ru, this message translates to:
  /// **'Партнёрский договор'**
  String get partnerContractHint;

  /// No description provided for @partnerContractNumber.
  ///
  /// In ru, this message translates to:
  /// **'Партнёрский договор № {number}'**
  String partnerContractNumber(String number);

  /// No description provided for @partnerSupportHint.
  ///
  /// In ru, this message translates to:
  /// **'Чат с ZEUS'**
  String get partnerSupportHint;

  /// No description provided for @partnerLogoutTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get partnerLogoutTitle;

  /// No description provided for @partnerLogoutText.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы войти снова, понадобится SMS-код.'**
  String get partnerLogoutText;

  /// No description provided for @partnerLogoutPhone.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы войти снова, понадобится SMS-код на номер {phone}'**
  String partnerLogoutPhone(String phone);

  /// No description provided for @partnerCompanyCard.
  ///
  /// In ru, this message translates to:
  /// **'Компания'**
  String get partnerCompanyCard;

  /// No description provided for @partnerCompanyName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get partnerCompanyName;

  /// No description provided for @partnerTaxId.
  ///
  /// In ru, this message translates to:
  /// **'БИН / ИНН'**
  String get partnerTaxId;

  /// No description provided for @partnerContact.
  ///
  /// In ru, this message translates to:
  /// **'Контактное лицо'**
  String get partnerContact;

  /// No description provided for @partnerLoginPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон для входа'**
  String get partnerLoginPhone;

  /// No description provided for @partnerBank.
  ///
  /// In ru, this message translates to:
  /// **'Банк'**
  String get partnerBank;

  /// No description provided for @partnerAccount.
  ///
  /// In ru, this message translates to:
  /// **'Счёт'**
  String get partnerAccount;

  /// No description provided for @partnerSchedule.
  ///
  /// In ru, this message translates to:
  /// **'График'**
  String get partnerSchedule;

  /// No description provided for @partnerMonthly.
  ///
  /// In ru, this message translates to:
  /// **'Ежемесячно'**
  String get partnerMonthly;

  /// No description provided for @partnerShare.
  ///
  /// In ru, this message translates to:
  /// **'Доля партнёра'**
  String get partnerShare;

  /// No description provided for @partnerRequisitesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Как изменить реквизиты'**
  String get partnerRequisitesTitle;

  /// No description provided for @partnerRequisitesHint.
  ///
  /// In ru, this message translates to:
  /// **'Через поддержку ZEUS — так мы защищаем ваши выплаты'**
  String get partnerRequisitesHint;

  /// No description provided for @partnerContractCard.
  ///
  /// In ru, this message translates to:
  /// **'Партнёрский договор'**
  String get partnerContractCard;

  /// No description provided for @partnerContractActive.
  ///
  /// In ru, this message translates to:
  /// **'Действует'**
  String get partnerContractActive;

  /// No description provided for @partnerContractOver.
  ///
  /// In ru, this message translates to:
  /// **'Истёк'**
  String get partnerContractOver;

  /// No description provided for @partnerContractDates.
  ///
  /// In ru, this message translates to:
  /// **'с {from} до {to}'**
  String partnerContractDates(String from, String to);

  /// No description provided for @partnerContractOpen.
  ///
  /// In ru, this message translates to:
  /// **'с {from}, бессрочный'**
  String partnerContractOpen(String from);

  /// No description provided for @partnerTerms.
  ///
  /// In ru, this message translates to:
  /// **'Условия'**
  String get partnerTerms;

  /// No description provided for @partnerMaintenance.
  ///
  /// In ru, this message translates to:
  /// **'Обслуживание станций'**
  String get partnerMaintenance;

  /// No description provided for @partnerNoDocuments.
  ///
  /// In ru, this message translates to:
  /// **'Документов пока нет'**
  String get partnerNoDocuments;

  /// No description provided for @partnerKb.
  ///
  /// In ru, this message translates to:
  /// **'{n} КБ'**
  String partnerKb(int n);

  /// No description provided for @partnerMb.
  ///
  /// In ru, this message translates to:
  /// **'{n} МБ'**
  String partnerMb(String n);

  /// No description provided for @supportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка 24/7'**
  String get supportTitle;

  /// No description provided for @supportOnline.
  ///
  /// In ru, this message translates to:
  /// **'На связи • ответим за пару минут'**
  String get supportOnline;

  /// No description provided for @supportToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get supportToday;

  /// No description provided for @supportYesterday.
  ///
  /// In ru, this message translates to:
  /// **'Вчера'**
  String get supportYesterday;

  /// No description provided for @supportTeam.
  ///
  /// In ru, this message translates to:
  /// **'Команда ZEUS'**
  String get supportTeam;

  /// No description provided for @supportGreeting.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте!\nПоможем с зарядкой, оплатой\nи любым вопросом о ZEUS.'**
  String get supportGreeting;

  /// No description provided for @supportTopicsTitle.
  ///
  /// In ru, this message translates to:
  /// **'С чем нужна помощь?'**
  String get supportTopicsTitle;

  /// No description provided for @supportTopicsHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите тему или напишите нам'**
  String get supportTopicsHint;

  /// No description provided for @supportTopicCharging.
  ///
  /// In ru, this message translates to:
  /// **'Не начинается зарядка'**
  String get supportTopicCharging;

  /// No description provided for @supportTopicPayment.
  ///
  /// In ru, this message translates to:
  /// **'Оплата и возврат'**
  String get supportTopicPayment;

  /// No description provided for @supportTopicOther.
  ///
  /// In ru, this message translates to:
  /// **'Другой вопрос'**
  String get supportTopicOther;

  /// No description provided for @supportAroundClock.
  ///
  /// In ru, this message translates to:
  /// **'Помогаем круглосуточно'**
  String get supportAroundClock;

  /// No description provided for @supportQueueTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вы в очереди'**
  String get supportQueueTitle;

  /// No description provided for @supportQueueBody.
  ///
  /// In ru, this message translates to:
  /// **'Специалист скоро подключится.\nОбычно это занимает до 2 минут.'**
  String get supportQueueBody;

  /// No description provided for @supportQueueHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно свернуть чат — переписка сохранится'**
  String get supportQueueHint;

  /// No description provided for @supportQueueCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отменить ожидание'**
  String get supportQueueCancel;

  /// No description provided for @supportTyping.
  ///
  /// In ru, this message translates to:
  /// **'Команда ZEUS печатает…'**
  String get supportTyping;

  /// No description provided for @supportOfflineTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нет подключения к интернету'**
  String get supportOfflineTitle;

  /// No description provided for @supportOfflineBody.
  ///
  /// In ru, this message translates to:
  /// **'Отправим сообщение, когда появится сеть'**
  String get supportOfflineBody;

  /// No description provided for @supportSaved.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения и черновик сохранены'**
  String get supportSaved;

  /// No description provided for @supportNotSent.
  ///
  /// In ru, this message translates to:
  /// **'Не отправлено'**
  String get supportNotSent;

  /// No description provided for @supportSendFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить сообщение'**
  String get supportSendFailed;

  /// No description provided for @supportRetry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить отправку'**
  String get supportRetry;

  /// No description provided for @supportTextSaved.
  ///
  /// In ru, this message translates to:
  /// **'Текст сохранён. Попробуйте ещё раз.'**
  String get supportTextSaved;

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

  /// No description provided for @supportEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get supportEdit;

  /// No description provided for @supportDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get supportDelete;

  /// No description provided for @supportEditing.
  ///
  /// In ru, this message translates to:
  /// **'Редактирование'**
  String get supportEditing;

  /// No description provided for @supportDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить сообщение?'**
  String get supportDeleteTitle;

  /// No description provided for @supportDeleteText.
  ///
  /// In ru, this message translates to:
  /// **'Оно исчезнет у вас и у оператора, в чате останется «Сообщение удалено».'**
  String get supportDeleteText;

  /// No description provided for @supportInputHint.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение'**
  String get supportInputHint;

  /// No description provided for @supportQuickDone.
  ///
  /// In ru, this message translates to:
  /// **'Всё получилось'**
  String get supportQuickDone;

  /// No description provided for @supportQuickNotHelped.
  ///
  /// In ru, this message translates to:
  /// **'Не помогло'**
  String get supportQuickNotHelped;

  /// No description provided for @supportClosed.
  ///
  /// In ru, this message translates to:
  /// **'Диалог завершён • {time}'**
  String supportClosed(String time);

  /// No description provided for @supportRateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мы помогли решить вопрос?'**
  String get supportRateTitle;

  /// No description provided for @supportRateHint.
  ///
  /// In ru, this message translates to:
  /// **'Оцените работу команды ZEUS'**
  String get supportRateHint;

  /// No description provided for @supportRateBad.
  ///
  /// In ru, this message translates to:
  /// **'Не помогли'**
  String get supportRateBad;

  /// No description provided for @supportRateGood.
  ///
  /// In ru, this message translates to:
  /// **'Отлично'**
  String get supportRateGood;

  /// No description provided for @supportRateSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить оценку'**
  String get supportRateSend;

  /// No description provided for @supportRatedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо за оценку!'**
  String get supportRatedTitle;

  /// No description provided for @supportRatedBody.
  ///
  /// In ru, this message translates to:
  /// **'Ваш отзыв помогает нам стать лучше'**
  String get supportRatedBody;

  /// No description provided for @supportRatedValue.
  ///
  /// In ru, this message translates to:
  /// **'Ваша оценка: {n} из 5'**
  String supportRatedValue(int n);

  /// No description provided for @supportNewQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Задать новый вопрос'**
  String get supportNewQuestion;

  /// No description provided for @supportPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get supportPhoto;

  /// No description provided for @supportSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get supportSend;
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
