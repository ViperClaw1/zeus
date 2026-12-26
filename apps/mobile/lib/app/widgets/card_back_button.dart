import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Back; from a screen opened by a push, with nothing under it, — to the home
/// of the role (`/client` or `/partner`).
void goBack(BuildContext context) => context.canPop()
    ? context.pop()
    : context.go('/${GoRouterState.of(context).uri.pathSegments.first}');

/// «Кнопка / Назад» (466:2642): white 36×36, radius 12.
class CardBackButton extends StatelessWidget {
  const CardBackButton({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => goBack(context),
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context).back,
        child: const SizedBox.square(
          dimension: 36,
          child: Center(child: ZeusIcon(ZeusIcons.arrowLeft)),
        ),
      ),
    ),
  );
}
