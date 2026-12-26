import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/features/auth/data/auth_repository.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

import '../../helpers.dart';

class _AuthApi implements api.AuthApi {
  api.OtpRequest? sent;

  @override
  dynamic noSuchMethod(Invocation i) {
    sent = i.namedArguments[#otpRequest] as api.OtpRequest;
    return Future<Never>.error(const NetworkFailure());
  }
}

void main() {
  test('AuthRepository sends the language of the SMS', () async {
    final authApi = _AuthApi();
    await expectLater(
      AuthRepository(authApi, TokenStorage()).requestOtp('+77001234567', 'kk'),
      throwsA(isA<AppFailure>()),
    );
    expect(authApi.sent!.toJson(), {'phone': '+77001234567', 'language': 'kk'});
  });

  late FakeAuthRepository repo;
  late ProviderContainer container;

  AuthController auth() => container.read(authControllerProvider.notifier);
  Role? session() => container.read(sessionProvider);

  setUp(() {
    repo = FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  group('AuthController', () {
    test('verify success signs in with the role from the server', () async {
      repo.verifyRole = Role.partner;
      final failure = await auth().verify('+77001234567', '000000');
      expect(failure, isNull);
      expect(session(), Role.partner);
      expect(container.read(authControllerProvider).isLoading, isFalse);
    });

    test('verify failure is returned, session untouched', () async {
      repo.verifyFailure = const OtpInvalidFailure();
      final failure = await auth().verify('+77001234567', '111111');
      expect(failure, isA<OtpInvalidFailure>());
      expect(session(), isNull);
      expect(container.read(authControllerProvider).isLoading, isFalse);
    });

    test('requestOtp passes rate limit through', () async {
      repo.otpFailure = const RateLimitedFailure(Duration(seconds: 42));
      final failure = await auth().requestOtp('+77001234567', 'ru');
      expect((failure! as RateLimitedFailure).retryAfter.inSeconds, 42);
    });

    test('logout clears the session', () async {
      container.read(sessionProvider.notifier).state = Role.client;
      await auth().logout();
      expect(session(), isNull);
      expect(repo.calls, ['logout']);
    });
  });

  group('authRedirect', () {
    test('signed out → only /login screens', () {
      expect(authRedirect(null, '/client'), '/login');
      expect(authRedirect(null, '/login/code'), isNull);
    });

    test('signed in → shell of the role, never login or the other shell', () {
      expect(authRedirect(Role.client, '/login'), '/client');
      expect(authRedirect(Role.partner, '/login/code'), '/partner');
      expect(authRedirect(Role.client, '/partner'), '/client');
      expect(authRedirect(Role.partner, '/partner'), isNull);
    });

    test('first launch → onboarding, wherever it starts', () {
      expect(
        authRedirect(null, '/login', onboardingSeen: false),
        '/onboarding',
      );
      expect(authRedirect(null, '/onboarding', onboardingSeen: false), isNull);
    });

    test('onboarding seen or signed in → no onboarding', () {
      expect(authRedirect(null, '/onboarding'), '/login');
      expect(
        authRedirect(Role.client, '/onboarding', onboardingSeen: false),
        '/client',
      );
    });
  });
}
