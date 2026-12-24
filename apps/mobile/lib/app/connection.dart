import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// False after a request or the stations socket failed to reach the server;
/// true again on any answer or a (re)connect. No probing: the socket retries
/// by itself while signed in, signed out the next tap does.
final onlineProvider = NotifierProvider<OnlineNotifier, bool>(
  OnlineNotifier.new,
);

class OnlineNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void reached() => state = true;

  void lost() => state = false;
}

/// Feeds [onlineProvider] from dio. A slow answer (receive timeout) is not
/// «offline»: the server was reached.
class ConnectionWatch extends Interceptor {
  ConnectionWatch(this._online);

  final OnlineNotifier _online;

  static const Set<DioExceptionType> _unreachable = {
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
  };

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _online.reached();
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) {
      _online.reached();
    } else if (_unreachable.contains(err.type)) {
      _online.lost();
    }
    handler.next(err);
  }
}

/// Above every screen while offline; the screen below keeps its content.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(onlineProvider)) return child;
    final top = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        Material(
          color: ZeusColors.warningSurface,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, top + 8, 16, 8),
            child: Row(
              spacing: 8,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 18,
                  color: ZeusColors.warningText,
                ),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).offlineBanner,
                    style: ZeusTextStyles.caption.copyWith(
                      color: ZeusColors.warningText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
