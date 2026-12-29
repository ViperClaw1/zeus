import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:zeus_mobile/features/support/data/support_repository.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

String hhmm(DateTime t) => DateFormat.Hm().format(t);

/// «Сегодня», «Вчера» or the date, over the first message of a day.
class DayLabel extends StatelessWidget {
  const DayLabel(this.day, {super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final d = DateUtils.dateOnly(day);
    final text = d == today
        ? l10n.supportToday
        : d == today.subtract(const Duration(days: 1))
        ? l10n.supportYesterday
        : DateFormat.yMMMMd(
            Localizations.localeOf(context).toString(),
          ).format(d);
    return Text(
      text,
      textAlign: TextAlign.center,
      style: ZeusTextStyles.captionSmall.copyWith(
        color: ZeusColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// Operator — white on the left with «Команда ZEUS»; own — dark on the right
/// with «✓» once on the server. System messages are not shown as bubbles.
/// [onHold] — a long press on an own message; [actions] — the icons it brings
/// to the bottom line of the bubble.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.ticketId,
    this.onHold,
    this.actions,
    super.key,
  });

  final SupportMessage message;
  final String? ticketId;
  final VoidCallback? onHold;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = message;
    final own = m.author == MessageAuthor.user;
    final failed = m.delivery == Delivery.failed;
    final at = m.edited && !m.deleted
        ? '${l10n.supportEdited}  ${hhmm(m.createdAt)}'
        : hhmm(m.createdAt);
    final time = switch (m.delivery) {
      Delivery.failed => '$at  •  ${l10n.supportNotSent}',
      Delivery.sending => at,
      Delivery.sent => own ? '$at  ✓' : at,
    };
    final ink = own ? ZeusColors.surfaceCard : ZeusColors.textPrimary;
    final muted = own ? ZeusColors.textOnDarkMuted : ZeusColors.textSecondary;
    return Align(
      alignment: own ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onHold,
        child: Container(
          constraints: BoxConstraints(maxWidth: own ? 268 : 304),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 9),
          decoration: BoxDecoration(
            color: own ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
            border: failed
                ? Border.all(color: ZeusColors.statusError, width: 1.5)
                : null,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(own ? 18 : 5),
              bottomRight: Radius.circular(own ? 5 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!own) ...[
                Text(
                  l10n.supportTeam,
                  style: ZeusTextStyles.captionSmall.copyWith(
                    color: ZeusColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              if (m.hasPhoto || m.localPhoto != null) ...[
                _Photo(message: m, ticketId: ticketId),
                const SizedBox(height: 6),
              ],
              if (m.deleted)
                Text(
                  l10n.supportDeleted,
                  style: ZeusTextStyles.body.copyWith(
                    color: muted,
                    fontStyle: FontStyle.italic,
                  ),
                )
              else if (m.text != null)
                Text(m.text!, style: ZeusTextStyles.body.copyWith(color: ink)),
              const SizedBox(height: 5),
              Row(
                children: [
                  ?actions,
                  Expanded(
                    child: Text(
                      time,
                      textAlign: TextAlign.right,
                      style: ZeusTextStyles.micro.copyWith(color: muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The local bytes while sending, else loaded through the API (private).
class _Photo extends ConsumerWidget {
  const _Photo({required this.message, required this.ticketId});

  final SupportMessage message;
  final String? ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = message.localPhoto;
    final bytes =
        local ??
        (ticketId == null
            ? null
            : ref
                  .watch(supportPhotoProvider((ticketId!, message.id)))
                  .valueOrNull);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 180,
        child: bytes == null
            ? const ColoredBox(
                color: ZeusColors.surfaceInput,
                child: Center(child: CircularProgressIndicator()),
              )
            : Image.memory(
                bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: ZeusColors.surfaceInput),
              ),
      ),
    );
  }
}

/// «Не удалось отправить сообщение», «Повторить отправку», «Текст сохранён».
class SendFailed extends StatelessWidget {
  const SendFailed({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: 268,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.supportSendFailed,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.statusError,
              ),
            ),
            const SizedBox(height: 16),
            ZeusButton(label: l10n.supportRetry, onPressed: onRetry),
            const SizedBox(height: 16),
            Text(
              l10n.supportTextSaved,
              style: ZeusTextStyles.captionSmall.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «…» bubble (218:926) and «Команда ZEUS печатает…».
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SvgPicture.asset('assets/support/typing.svg', width: 82, height: 44),
      const SizedBox(height: 16),
      Text(
        AppLocalizations.of(context).supportTyping,
        style: ZeusTextStyles.captionSmall.copyWith(
          color: ZeusColors.textSecondary,
        ),
      ),
    ],
  );
}
