import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/app/web_lock.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

/// Access token in memory only; refresh is the `zeus_rt` cookie (ADR-0015).
final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage.memory(),
);

/// `withCredentials`: the browser sends the refresh cookie cross-origin in
/// dev (`flutter run` port ≠ API port); in prod admin and API share a domain.
final _dioOptionsProvider = Provider<BaseOptions>(
  (ref) => BaseOptions(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    extra: {'withCredentials': true},
  ),
);

final authInterceptorProvider = Provider<AuthInterceptor>(
  (ref) => AuthInterceptor(
    storage: ref.watch(tokenStorageProvider),
    plainDio: Dio(ref.watch(_dioOptionsProvider)),
    onSessionExpired: () => ref.read(sessionProvider.notifier).state = null,
    cookieRefresh: true,
    refreshLock: withRefreshLock,
  ),
);

final dioProvider = Provider<Dio>(
  (ref) => Dio(ref.watch(_dioOptionsProvider))
    ..interceptors.addAll([
      const StationCommandTimeout(),
      const UploadTimeout(),
      const DateQueryInterceptor(),
      ref.watch(authInterceptorProvider),
    ]),
);

/// `interceptors: []` — auth is ours ([AuthInterceptor]), not the generator's.
final zeusApiProvider = Provider<api.ZeusApi>(
  (ref) => api.ZeusApi(dio: ref.watch(dioProvider), interceptors: const []),
);
