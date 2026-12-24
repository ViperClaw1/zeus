import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/connection.dart';
import 'package:zeus_mobile/app/widgets/failure_view.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// Answers [status], or fails with [fail] before reaching the server.
class _Adapter implements HttpClientAdapter {
  DioExceptionType? fail;
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (fail case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    return ResponseBody.fromString(
      '{}',
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'unreachable → offline; a slow answer stays; any answer → online',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final adapter = _Adapter();
      final dio = Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(
          ConnectionWatch(container.read(onlineProvider.notifier)),
        );
      Future<void> call() =>
          dio.get<void>('http://test/x').then((_) {}, onError: (_) {});

      adapter.fail = DioExceptionType.connectionError;
      await call();
      expect(container.read(onlineProvider), isFalse);

      adapter.fail = DioExceptionType.receiveTimeout;
      await call();
      expect(container.read(onlineProvider), isFalse);

      adapter
        ..fail = null
        ..status = 500;
      await call();
      expect(container.read(onlineProvider), isTrue);

      adapter.fail = DioExceptionType.connectionTimeout;
      await call();
      expect(container.read(onlineProvider), isFalse);
    },
  );

  Future<ProviderContainer> pump(WidgetTester tester, Widget body) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => OfflineBanner(child: child!),
          home: Scaffold(body: body),
        ),
      ),
    );
    return container;
  }

  testWidgets('banner while offline, the screen stays', (tester) async {
    final container = await pump(tester, const Text('Карта'));
    const banner = 'Нет интернета. Данные могут быть устаревшими';
    expect(find.text(banner), findsNothing);

    container.read(onlineProvider.notifier).lost();
    await tester.pump();
    expect(find.text(banner), findsOneWidget);
    expect(find.text('Карта'), findsOneWidget);

    container.read(onlineProvider.notifier).reached();
    await tester.pump();
    expect(find.text(banner), findsNothing);
  });

  testWidgets('FailureView: icon by failure, no retry when not found', (
    tester,
  ) async {
    var retries = 0;
    await pump(
      tester,
      Column(
        children: [
          Expanded(
            child: FailureView(
              error: const NetworkFailure(),
              onRetry: () => retries++,
            ),
          ),
          Expanded(
            child: FailureView(error: StateError('x'), onRetry: () {}),
          ),
          Expanded(
            child: FailureView(
              error: const NotFoundFailure(),
              onRetry: () {},
            ),
          ),
        ],
      ),
    );
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(
      find.text('Что-то пошло не так. Попробуйте ещё раз'),
      findsOneWidget,
    );
    expect(find.text('Повторить'), findsNWidgets(2));
    await tester.tap(find.text('Повторить').first);
    expect(retries, 1);
  });
}
