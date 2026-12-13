import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

class ZeusAdminApp extends ConsumerWidget {
  const ZeusAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ZeusTheme.light(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ru first: fallback for unsupported browser locales.
      supportedLocales: const [Locale('ru'), Locale('kk')],
    );
  }
}
