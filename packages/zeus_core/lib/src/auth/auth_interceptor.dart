import 'package:dio/dio.dart';
import 'package:zeus_core/src/auth/role.dart';
import 'package:zeus_core/src/auth/token_storage.dart';

/// Adds `Authorization: Bearer` and, on 401, refreshes tokens once and retries.
///
/// [QueuedInterceptor] handles errors one at a time, so parallel 401s wait for
/// the first refresh and then just retry with the new token (refresh tokens
/// are single-use — a second refresh would revoke the whole chain). Callers
/// outside dio (the realtime socket) go through [freshAccessToken], which
/// shares the same in-flight refresh.
///
/// `cookieRefresh` (admin web, ADR-0015): the refresh token is an httpOnly
/// cookie, so `/auth/refresh` goes without a body. `refreshLock` wraps every
/// refresh, e.g. in a Web Lock shared by browser tabs: tabs share one cookie,
/// and two parallel refreshes of one token revoke the whole chain.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage storage,
    required Dio plainDio,
    required void Function() onSessionExpired,
    bool cookieRefresh = false,
    Future<bool> Function(Future<bool> Function() refresh)? refreshLock,
  }) : _storage = storage,
       _plain = plainDio,
       _onSessionExpired = onSessionExpired,
       _cookieRefresh = cookieRefresh,
       _refreshLock = refreshLock;

  final TokenStorage _storage;
  final bool _cookieRefresh;
  final Future<bool> Function(Future<bool> Function())? _refreshLock;

  /// Same base URL, no interceptors: used for `/auth/refresh` and retries.
  final Dio _plain;
  final void Function() _onSessionExpired;

  static bool _isAuthCall(RequestOptions o) => o.path.startsWith('/auth/');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.accessToken;
    if (token != null && !_isAuthCall(options)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || _isAuthCall(request)) {
      return handler.next(err);
    }

    final current = _storage.accessToken;
    final refreshedMeanwhile =
        current != null &&
        request.headers['Authorization'] != 'Bearer $current';
    if (!refreshedMeanwhile && !await _refreshOnce()) {
      return handler.next(err);
    }

    try {
      request.headers['Authorization'] = 'Bearer ${_storage.accessToken}';
      // A form can be sent only once.
      if (request.data case final FormData form) request.data = form.clone();
      handler.resolve(await _plain.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Access token for a non-dio caller: the current one, unless it is
  /// missing (cold start: it lives in memory only) or the server just
  /// [rejected] it — then one shared refresh. Null: signed out or the refresh
  /// failed (network) — try later.
  Future<String?> freshAccessToken({String? rejected}) async {
    final current = _storage.accessToken;
    if (current != null && current != rejected) return current;
    return await _refreshOnce() ? _storage.accessToken : null;
  }

  Future<bool>? _refreshing;

  /// Concurrent callers share one refresh request.
  Future<bool> _refreshOnce() =>
      _refreshing ??= (_refreshLock?.call(_refresh) ?? _refresh()).whenComplete(
        () => _refreshing = null,
      );

  /// `false` → caller passes the original 401 on. Network errors keep the
  /// session; only a rejected refresh token (401, or 403 `origin_forbidden`
  /// for the cookie) signs the user out.
  Future<bool> _refresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null && !_cookieRefresh) {
      await _expire();
      return false;
    }
    try {
      final res = await _plain.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: refreshToken == null ? null : {'refreshToken': refreshToken},
      );
      final body = res.data!;
      await _storage.save(
        accessToken: body['accessToken'] as String,
        refreshToken: body['refreshToken'] as String?,
        role: Role.tryParse(body['role'] as String?) ?? Role.client,
      );
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) await _expire();
      return false;
    }
  }

  Future<void> _expire() async {
    await _storage.clear();
    _onSessionExpired();
  }
}
