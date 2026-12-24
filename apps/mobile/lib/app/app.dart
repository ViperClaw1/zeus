import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/app/connection.dart';
import 'package:zeus_mobile/app/language_controller.dart';
import 'package:zeus_mobile/app/push/push_controller.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

class ZeusApp extends ConsumerWidget {
  const ZeusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushControllerProvider);
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          OfflineBanner(child: child ?? const SizedBox.shrink()),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ZeusTheme.light(),
      locale: ref.watch(languageProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ru first: fallback for unsupported device locales.
      supportedLocales: const [Locale('ru'), Locale('kk')],
    );
  }
}
