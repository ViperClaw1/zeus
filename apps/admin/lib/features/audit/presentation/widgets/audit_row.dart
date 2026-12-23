import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

const _flex = [12, 16, 16, 16, 40];

/// Narrower than this the rows become cards.
const auditTableMinWidth = 900.0;

/// Money fields of `before` / `after` are tiyn.
const _money = {'pricePerKwh', 'idleFeePerMinute', 'amount'};

String _value(String field, Object? v) => switch (v) {
  null => '—',
  final int tiyn when _money.contains(field.split('.').last) => formatTenge(
    tiyn,
    withTiyn: true,
  ),
  final List<Object?> list => list.join(', '),
  _ => '$v',
};

/// `field: before → after`, one change a line.
String auditChanges(AuditEntry e) => [
  for (final (field, was, now) in e.changes)
    '$field: ${_value(field, was)} → ${_value(field, now)}',
].join('\n');

Widget _cells(List<Widget> cells) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final (i, cell) in cells.indexed)
      Expanded(
        flex: _flex[i],
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Align(alignment: Alignment.centerLeft, child: cell),
        ),
      ),
  ],
);

class AuditHeadRow extends StatelessWidget {
  const AuditHeadRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Text head(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.caption.copyWith(
        fontWeight: FontWeight.w500,
        color: ZeusColors.textSecondary,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(12),
      ),
      child: _cells([
        head(l.colTime),
        head(l.colAction),
        head(l.colWho),
        head(l.colWhat),
        head(l.colChanges),
      ]),
    );
  }
}

/// A tap on «кто» or «что» narrows the journal to it.
class AuditRow extends StatelessWidget {
  const AuditRow({
    required this.entry,
    required this.onActor,
    required this.onEntity,
    this.asCard = false,
    super.key,
  });

  final AuditEntry entry;
  final VoidCallback onActor;
  final VoidCallback onEntity;
  final bool asCard;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = entry;
    Text plain(String text, {int? lines = 1}) => Text(
      text,
      maxLines: lines,
      overflow: lines == null ? null : TextOverflow.ellipsis,
      style: ZeusTextStyles.body,
    );
    final time = plain(DateFormat('dd.MM.yyyy HH:mm').format(e.at));
    final action = Text(
      l.auditAction(e.action.replaceAll('.', '_'), e.action),
      style: ZeusTextStyles.label,
    );
    final who = _Link(
      text: e.actorName ?? l.auditDeleted,
      onTap: onActor,
    );
    final what = _Link(text: e.entityName ?? l.auditDeleted, onTap: onEntity);
    final changes = plain(auditChanges(e), lines: null);
    if (asCard) {
      return RowCard(
        title: action,
        badge: time,
        lines: [
          (l.colWho, who),
          (l.colWhat, what),
          if (e.changes.isNotEmpty) (l.colChanges, changes),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: _cells([time, action, who, what, changes]),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context).auditOnlyThis,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ZeusTextStyles.body.copyWith(color: ZeusColors.actionLink),
      ),
    ),
  );
}
