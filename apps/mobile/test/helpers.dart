import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/realtime/session_socket.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/auth/data/auth_repository.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';
import 'package:zeus_mobile/features/partner/data/file_sharer.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/profile/data/profile_repository.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';

import 'features/charging/fakes.dart';
import 'features/partner/fakes.dart';

/// Scripted repository: set the next failure / role, read what was called.
class FakeAuthRepository implements AuthRepository {
  AppFailure? otpFailure;
  AppFailure? verifyFailure;
  Role verifyRole = Role.client;
  final calls = <String>[];

  @override
  Future<void> requestOtp(String phone, String language) async {
    calls.add('otp $phone $language');
    if (otpFailure case final f?) throw f;
  }

  @override
  Future<Role> verify(String phone, String code) async {
    calls.add('verify $phone $code');
    if (verifyFailure case final f?) throw f;
    return verifyRole;
  }

  @override
  Future<void> logout() async => calls.add('logout');
}

/// Location without the platform: [me] or «no permission» (null).
class FakeLocation implements LocationRepository {
  FakeLocation([this.me]);

  final LatLon? me;

  @override
  Future<LatLon?> current({bool openSettings = false}) async => me;
}

/// The real map needs the native 2GIS SDK; an error keeps it unbuilt.
class _NoStations implements StationsRepository {
  @override
  Future<StationDetails> details(String id) => throw UnimplementedError();

  @override
  Future<List<Station>> list() async => throw const NetworkFailure();
}

/// In-memory onboarding flag.
class FakeFlagsStorage implements FlagsStorage {
  bool onboardingSeen = false;

  @override
  Future<bool> readOnboardingSeen() async => onboardingSeen;

  @override
  Future<void> markOnboardingSeen() async => onboardingSeen = true;

  String? language;

  @override
  Future<String?> readLanguage() async => language;

  @override
  Future<void> saveLanguage(String code) async => language = code;
}

/// Wallet history pages by cursor (`null` — the first one).
class FakeWallet implements WalletRepository {
  int money = 0;
  final pages = <String?, ({List<WalletTransaction> items, String? next})>{};

  @override
  Future<int> balance() async => money;

  @override
  Future<({List<WalletTransaction> items, String? next})> transactions({
    String? cursor,
  }) async => pages[cursor] ?? (items: <WalletTransaction>[], next: null);

  /// Saved cards; [topups] — what `POST /wallet/topups` answers, in order
  /// (the last one repeats); [failure] — what it throws instead.
  List<SavedCard> savedCards = [];
  final topups = <Topup>[
    const Topup(id: 't1', status: TopupStatus.succeeded, amount: 500000),
  ];
  AppFailure? failure;
  final requests = <({int amount, String key, String? card, bool save})>[];

  @override
  Future<Topup> createTopup({
    required int amount,
    required String idempotencyKey,
    String? savedCardId,
    bool saveCard = false,
  }) async {
    requests.add((
      amount: amount,
      key: idempotencyKey,
      card: savedCardId,
      save: saveCard,
    ));
    if (failure case final f?) throw f;
    return topups.length > 1 ? topups.removeAt(0) : topups.single;
  }

  /// The next scripted answer: polling a `pending` top-up.
  @override
  Future<Topup> topup(String id) async =>
      topups.length > 1 ? topups.removeAt(0) : topups.single;

  @override
  Future<List<SavedCard>> cards() async => savedCards;
}

/// `GET /me` / `DELETE /me`: [deleteFailure] is what a delete throws.
class FakeProfile implements ProfileRepository {
  String number = '+77001234567';
  AppFailure? deleteFailure;
  int deletes = 0;

  @override
  Future<String> phone() async => number;

  @override
  Future<void> deleteAccount() async {
    deletes++;
    if (deleteFailure case final f?) throw f;
  }
}

/// The real app (router, l10n, theme) with fake repository and storage.
/// Starts past the onboarding unless [flags] says it was not seen.
Future<ProviderContainer> pumpZeusApp(
  WidgetTester tester, {
  required FakeAuthRepository repo,
  Role? initialRole,
  FakeFlagsStorage? flags,
  FakeProfile? profile,
  FakeWallet? wallet,
  FakeSessions? sessions,
  FakePartner? partner,
  FileSharer? sharer,
  Locale locale = const Locale('ru'),
  int balance = 12443400,
}) async {
  // MaterialApp resolves against the device's preferred locales list.
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://test'),
      ),
      authRepositoryProvider.overrideWithValue(repo),
      initialRoleProvider.overrideWithValue(initialRole),
      if (flags != null) ...[
        flagsStorageProvider.overrideWithValue(flags),
        initialOnboardingSeenProvider.overrideWithValue(flags.onboardingSeen),
      ],
      stationsRepositoryProvider.overrideWithValue(_NoStations()),
      stationsSocketProvider.overrideWithValue(null),
      sessionSocketProvider.overrideWith((_, _) => null),
      balanceProvider.overrideWith((_) => balance),
      locationRepositoryProvider.overrideWithValue(FakeLocation()),
      profileRepositoryProvider.overrideWithValue(profile ?? FakeProfile()),
      sessionsRepositoryProvider.overrideWithValue(sessions ?? FakeSessions()),
      walletRepositoryProvider.overrideWithValue(wallet ?? FakeWallet()),
      partnerRepositoryProvider.overrideWithValue(partner ?? FakePartner()),
      if (sharer != null) fileSharerProvider.overrideWithValue(sharer),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const ZeusApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
