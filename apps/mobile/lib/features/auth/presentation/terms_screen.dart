import 'package:flutter/material.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Условия использования». ponytail: placeholder text until the customer
/// provides the terms (docs/design.md, open question 2).
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.termsTitle)),
      body: Center(
        child: Text(l10n.comingSoon, style: ZeusTextStyles.bodyLarge),
      ),
    );
  }
}
