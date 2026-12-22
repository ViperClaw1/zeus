import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// White card of the chat states (radius 20).
class ChatCard extends StatelessWidget {
  const ChatCard({required this.child, this.center = false, super.key});

  final Widget child;
  final bool center;

  @override
  Widget build(BuildContext context) => Container(
    padding: center
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
        : const EdgeInsets.fromLTRB(16, 18, 16, 16),
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}

TextStyle get _title => ZeusTextStyles.heading3.copyWith(fontSize: 18);
TextStyle get chatHint =>
    ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary);

/// 01 «С чем нужна помощь?» (218:806).
class TopicsCard extends StatelessWidget {
  const TopicsCard({required this.onTopic, super.key});

  final void Function(SupportTopic topic, String label) onTopic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topics = {
      SupportTopic.charging: l10n.supportTopicCharging,
      SupportTopic.payment: l10n.supportTopicPayment,
      SupportTopic.other: l10n.supportTopicOther,
    };
    return ChatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.supportTopicsTitle, style: _title),
          const SizedBox(height: 8),
          Text(l10n.supportTopicsHint, style: chatHint),
          for (final MapEntry(key: topic, value: label) in topics.entries) ...[
            const SizedBox(height: 8),
            Material(
              color: ZeusColors.surfaceInput,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onTopic(topic, label),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: ZeusTextStyles.body.copyWith(fontSize: 13),
                        ),
                      ),
                      Text(
                        '›',
                        style: ZeusTextStyles.bodyLarge.copyWith(fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 03 «Вы в очереди» (218:911).
class QueueCard extends StatelessWidget {
  const QueueCard({required this.onCancel, super.key});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ChatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.supportQueueTitle, style: _title),
          const SizedBox(height: 10),
          Text(
            l10n.supportQueueBody,
            style: ZeusTextStyles.body.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: const LinearProgressIndicator(
              minHeight: 4,
              color: ZeusColors.brandTeal,
              backgroundColor: ZeusColors.backgroundApp,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.supportQueueHint,
            style: ZeusTextStyles.captionSmall.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8),
                foregroundColor: ZeusColors.textPrimary,
                textStyle: ZeusTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(l10n.supportQueueCancel),
            ),
          ),
        ],
      ),
    );
  }
}

/// 06 «Нет подключения к интернету» (218:940).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const ink = ZeusColors.warningText;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: ZeusColors.warningSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.supportOfflineTitle,
            style: ZeusTextStyles.label.copyWith(color: ink),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.supportOfflineBody,
            style: ZeusTextStyles.captionSmall.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

/// «Всё получилось» / «Не помогло» (217:7049).
class QuickReplies extends StatelessWidget {
  const QuickReplies({
    required this.onDone,
    required this.onNotHelped,
    super.key,
  });

  final VoidCallback onDone;
  final VoidCallback onNotHelped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget chip(String label, VoidCallback onTap) => Material(
      color: ZeusColors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ZeusColors.brandCyan),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 32,
          constraints: const BoxConstraints(minWidth: 131),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: ZeusTextStyles.captionSmall.copyWith(
              color: ZeusColors.surfaceCard,
              fontWeight: FontWeight.w500,
              height: 15 / 11,
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        chip(l10n.supportQuickDone, onDone),
        const SizedBox(width: 8),
        chip(l10n.supportQuickNotHelped, onNotHelped),
      ],
    );
  }
}
