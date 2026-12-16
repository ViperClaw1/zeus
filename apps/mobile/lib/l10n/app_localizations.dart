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

  /// No description provided for @partnerHome.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет партнёра появится здесь'**
  String get partnerHome;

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

  /// No description provided for @limitTitle.
  ///
  /// In ru, this message translates to:
  /// **'Лимит зарядки'**
  String get limitTitle;

  /// No description provided for @unitTenge.
  ///
  /// In ru, this message translates to:
  /// **'₸'**
  String get unitTenge;

  /// No description provided for @unitKwh.
  ///
  /// In ru, this message translates to:
  /// **'кВт·ч'**
  String get unitKwh;

  /// No description provided for @kwhValue.
  ///
  /// In ru, this message translates to:
  /// **'{n} кВт·ч'**
  String kwhValue(int n);

  /// No description provided for @limitApprox.
  ///
  /// In ru, this message translates to:
  /// **'≈ {value} по {price} за 1 кВт·ч'**
  String limitApprox(String value, String price);

  /// No description provided for @limitCustomMoney.
  ///
  /// In ru, this message translates to:
  /// **'Своя сумма, ₸'**
  String get limitCustomMoney;

  /// No description provided for @limitCustomEnergy.
  ///
  /// In ru, this message translates to:
  /// **'Своё значение, кВт·ч'**
  String get limitCustomEnergy;

  /// No description provided for @limitMinMoney.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 100 ₸'**
  String get limitMinMoney;

  /// No description provided for @limitMinEnergy.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 1 кВт·ч'**
  String get limitMinEnergy;

  /// No description provided for @limitLowBalance.
  ///
  /// In ru, this message translates to:
  /// **'На балансе меньше 100 ₸. Пополните его, чтобы начать зарядку.'**
  String get limitLowBalance;

  /// No description provided for @limitOverBalance.
  ///
  /// In ru, this message translates to:
  /// **'Лимит больше баланса. Уменьшите лимит или пополните баланс.'**
  String get limitOverBalance;

  /// No description provided for @balanceLine.
  ///
  /// In ru, this message translates to:
  /// **'Баланс: {amount}'**
  String balanceLine(String amount);

  /// No description provided for @topUpBalance.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить баланс'**
  String get topUpBalance;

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
  /// **'Пополните баланс, чтобы начать зарядку с этим лимитом.'**
  String get insufficientFundsHint;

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
  /// **'Станция не на связи. Попробуйте позже.'**
  String get errorStationOffline;

  /// No description provided for @errorValidation.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте лимит зарядки'**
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

  /// No description provided for @gaugeLimit.
  ///
  /// In ru, this message translates to:
  /// **'Лимит'**
  String get gaugeLimit;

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

  /// No description provided for @summaryStopLowBalance.
  ///
  /// In ru, this message translates to:
  /// **'Остановлена: исчерпан лимит по сумме'**
  String get summaryStopLowBalance;

  /// No description provided for @summaryStopLimit.
  ///
  /// In ru, this message translates to:
  /// **'Остановлена: достигнут лимит кВт·ч'**
  String get summaryStopLimit;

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

  /// No description provided for @holdLow.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {amount} из лимита — скоро зарядка остановится'**
  String holdLow(String amount);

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
