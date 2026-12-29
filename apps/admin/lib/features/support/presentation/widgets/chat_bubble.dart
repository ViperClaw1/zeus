import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/features/support/data/support_repository.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

String hhmm(DateTime t) => DateFormat.Hm().format(t);

/// «Сегодня», «Вчера» or the date: a grey pill over the first message of a day.
class DayLabel extends StatelessWidget {
  const DayLabel(this.day, {super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(almatyTime(DateTime.now()));
    final d = DateUtils.dateOnly(day);
    final text = d == today
        ? l.today
        : d == today.subtract(const Duration(days: 1))
        ? l.yesterday
        : DateFormat.yMMMMd(
            Localizations.localeOf(context).toString(),
          ).format(d);
    return _Pill(
      color: ZeusColors.surfaceInput,
      child: Text(
        text,
        style: ZeusTextStyles.captionSmall.copyWith(
          color: ZeusColors.textSecondary,
        ),
      ),
    );
  }
}

/// A system line («Диалог завершён»): cyan pill in the middle (347:3933).
class SystemLine extends StatelessWidget {
  const SystemLine(this.message, {super.key});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) => _Pill(
    color: const Color(0x2945E0FF),
    child: Text(
      '${message.text ?? ''} · ${hhmm(message.createdAt)}',
      style: ZeusTextStyles.caption.copyWith(
        fontWeight: FontWeight.w500,
        color: ZeusColors.actionLink,
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    ),
  );
}

/// The user — grey on the left; the operator — dark on the right with «✓»
/// once on the server (347:3910, 347:3928). A failed one offers a retry.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    required this.ticketId,
    required this.onRetry,
    super.key,
  });

  final SupportMessage message;
  final String ticketId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = message;
    final own = m.author == MessageAuthor.operator;
    final ink = own ? ZeusColors.surfaceCard : ZeusColors.textPrimary;
    final meta = own ? ZeusColors.textMuted : ZeusColors.textSecondary;
    final text = m.text;
    final failed = m.delivery == Delivery.failed;
    final at = m.edited && !m.deleted
        ? '${l.supportEdited} ${hhmm(m.createdAt)}'
        : hhmm(m.createdAt);
    final time = switch (m.delivery) {
      Delivery.failed => '$at · ${l.notSentRetry}',
      Delivery.sending => at,
      Delivery.sent => own ? '$at ✓' : at,
    };
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 548),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: own ? ZeusColors.textPrimary : ZeusColors.surfaceInput,
        border: failed ? Border.all(color: ZeusColors.statusError) : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          if (m.hasPhoto || m.localPhoto != null)
            _Photo(message: m, ticketId: ticketId),
          if (m.deleted)
            SizedBox(
              width: double.infinity,
              child: Text(
                l.supportDeleted,
                style: ZeusTextStyles.body.copyWith(
                  color: meta,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else if (text != null)
            SizedBox(
              width: double.infinity,
              child: SelectableText(
                text,
                style: ZeusTextStyles.body.copyWith(color: ink),
              ),
            ),
          Text(
            time,
            style: ZeusTextStyles.captionSmall.copyWith(
              color: failed ? ZeusColors.statusError : meta,
            ),
          ),
        ],
      ),
    );
    return Align(
      alignment: own ? Alignment.centerRight : Alignment.centerLeft,
      child: IntrinsicWidth(
        child: failed
            ? InkWell(
                onTap: onRetry,
                borderRadius: BorderRadius.circular(16),
                child: bubble,
              )
            : bubble,
      ),
    );
  }
}

/// 240×120 (347:3916): the picked bytes while sending, then from the API.
class _Photo extends ConsumerWidget {
  const _Photo({required this.message, required this.ticketId});

  final SupportMessage message;
  final String ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = message.localPhoto;
    final bytes =
        local ??
        ref.watch(supportPhotoProvider((ticketId, message.id))).valueOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 240,
        height: 120,
        color: ZeusColors.textPrimary,
        alignment: Alignment.center,
        child: bytes == null
            ? const ZeusIcon(
                ZeusIcons.gallery,
                size: 28,
                color: ZeusColors.textMuted,
              )
            : Image.memory(
                bytes,
                width: 240,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ZeusIcon(
                  ZeusIcons.gallery,
                  size: 28,
                  color: ZeusColors.textMuted,
                ),
              ),
      ),
    );
  }
}

/// «печатает…» under the last message on the user's side.
class TypingLine extends StatelessWidget {
  const TypingLine({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Text(
    '$name ${AppLocalizations.of(context).userTyping}',
    style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
  );
}
