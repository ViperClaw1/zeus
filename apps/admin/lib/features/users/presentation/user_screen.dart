import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/features/users/presentation/widgets/active_charge.dart';
import 'package:zeus_admin/features/users/presentation/widgets/partner_documents.dart';
import 'package:zeus_admin/features/users/presentation/widgets/partner_requisites.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_charges.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_info.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_toolbar.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «03.1 Пользователь · карточка» (646:22106). A client has the totals, the
/// running charge and the history; a partner — requisites and documents.
class UserScreen extends ConsumerWidget {
  const UserScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // A failed refresh keeps the card.
    return switch (ref.watch(userCardProvider(id))) {
      AsyncValue(valueOrNull: final card?) => _Body(card: card),
      AsyncError(:final error) => AdminCard(
        child: ErrorView(
          message: switch (AppFailure.from(error)) {
            NotFoundFailure() => l.userNotFound,
            final f => f.message(l),
          },
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(userCardProvider(id)),
        ),
      ),
      _ => const AdminCard(child: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.card});

  final UserCard card;

  @override
  Widget build(BuildContext context) {
    final user = card.user;
    final active = card.active;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        UserToolbar(user: user),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                if (user.role == Role.client) _Kpi(card: card),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    SizedBox(width: 340, child: UserInfo(user: user)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 20,
                        children: [
                          if (active != null)
                            ActiveChargeBanner(userId: user.id, charge: active),
                          if (user.role == Role.client)
                            UserChargesCard(userId: user.id, active: active),
                          if (user.role == Role.partner) ...[
                            PartnerRequisitesCard(partnerId: user.id),
                            PartnerDocumentsCard(partnerId: user.id),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.card});

  final UserCard card;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = card.user.sessions;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          for (final tile in [
            ZeusKpiTile(
              value: '$n',
              label: l.kpiSessions,
              icon: ZeusIcons.flash,
            ),
            ZeusKpiTile(
              value: l.energy(card.energyWh),
              label: l.kpiConsumed,
              icon: ZeusIcons.electricity,
            ),
            ZeusKpiTile(
              value: formatTenge(card.spent),
              label: l.kpiSpent,
              icon: ZeusIcons.receipt2,
              trend: n == 0
                  ? null
                  : l.averageCheck(formatTenge(card.spent ~/ n)),
            ),
            ZeusKpiTile(
              value: n == 0 ? '—' : l.energy(card.energyWh ~/ n),
              label: l.kpiAverageCharge,
              icon: ZeusIcons.batteryCharging,
            ),
            ZeusKpiTile(
              value: formatTenge(card.user.balance),
              label: l.colBalance,
              icon: ZeusIcons.walletMoney,
            ),
          ])
            Expanded(child: tile),
        ],
      ),
    );
  }
}
