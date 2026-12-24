import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/connection.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';

/// Overridden in `bootstrap()`: the same instance whose role was read on start.
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final _dioOptionsProvider = Provider<BaseOptions>(
  (ref) => BaseOptions(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  ),
);

/// One instance for dio and the realtime socket: refreshes are shared.
final authInterceptorProvider = Provider<AuthInterceptor>(
  (ref) => AuthInterceptor(
    storage: ref.watch(tokenStorageProvider),
    plainDio: Dio(ref.watch(_dioOptionsProvider)),
    onSessionExpired: () => ref.read(sessionProvider.notifier).state = null,
  ),
);

final dioProvider = Provider<Dio>(
  (ref) => Dio(ref.watch(_dioOptionsProvider))
    ..interceptors.addAll([
      const SlowAnswerTimeout(),
      ConnectionWatch(ref.read(onlineProvider.notifier)),
      const DateQueryInterceptor(),
      ref.watch(authInterceptorProvider),
    ]),
);

/// `interceptors: []` — auth is ours ([AuthInterceptor]), not the generator's.
final zeusApiProvider = Provider<api.ZeusApi>(
  (ref) => api.ZeusApi(dio: ref.watch(dioProvider), interceptors: const []),
);
