import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';
import 'package:zeus_admin/features/audit/presentation/audit_controller.dart';
import 'package:zeus_admin/features/audit/presentation/widgets/audit_card.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/tariffs_card.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «08 Настройки» as far as the API goes (admin-panel.md): «Тарифы» and
/// «Журнал действий». Here, outside the features, because «История цены»
/// of a station opens the journal narrowed to it.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _journal = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Keeps the journal's filter across the tabs.
    ref.watch(auditFilterProvider);
    return AdminPage(
      header: [
        Row(
          spacing: 12,
          children: [
            ZeusTabChip(
              label: l.settingsTariffs,
              selected: !_journal,
              onTap: () => setState(() => _journal = false),
            ),
            ZeusTabChip(
              label: l.settingsAudit,
              selected: _journal,
              onTap: () => setState(() => _journal = true),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
      body: _journal
          ? const AuditCard()
          : TariffsCard(
              onHistory: (s) {
                ref.read(auditFilterProvider.notifier).state = AuditFilter(
                  group: 'station',
                  entityId: s.id,
                  entityName: s.number,
                );
                setState(() => _journal = true);
              },
            ),
    );
  }
}
