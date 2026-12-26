import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/charging/presentation/session_controller.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// How often and how many times an ended session is read again for its
/// receipt: 3 min; the server issues one in about a minute, a failed try is
/// repeated a minute later (spec wallet-payments).
const receiptPollInterval = Duration(seconds: 10);
const receiptPolls = 18;

/// The receipt opens outside the app.
Future<void> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// «Скачать чек PDF» of an ended session. The server sends no event when the
/// receipt is issued, so the session is read again while it is missing; after
/// [receiptPolls] the button says to look in the history. A free session gets
/// no receipt: nothing is shown.
class ReceiptButton extends ConsumerStatefulWidget {
  const ReceiptButton({required this.session, super.key});

  final ChargingSession session;

  @override
  ConsumerState<ReceiptButton> createState() => _ReceiptButtonState();
}

class _ReceiptButtonState extends ConsumerState<ReceiptButton> {
  late final Timer _timer;
  bool _late = false;

  bool get _waiting =>
      widget.session.cost > 0 && widget.session.receiptUrl == null;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(receiptPollInterval, _poll);
    if (!_waiting) _timer.cancel();
  }

  void _poll(Timer timer) {
    if (!_waiting) return timer.cancel();
    if (timer.tick > receiptPolls) {
      timer.cancel();
      setState(() => _late = true);
      return;
    }
    unawaited(ref.read(sessionProvider(widget.session.id).notifier).refresh());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.session.cost <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final url = widget.session.receiptUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ZeusButton(
        label: url != null
            ? l10n.receiptPdf
            : _late
            ? l10n.receiptLater
            : l10n.receiptPending,
        type: ZeusButtonType.light,
        trailing: url == null
            ? null
            : const ZeusIcon(
                ZeusIcons.download,
                size: 13,
                color: ZeusColors.brandCyan,
              ),
        onPressed: url == null ? null : () => _open(url),
      ),
    );
  }
}

/// «Чек» in a row of the charging history and of the wallet.
class ReceiptChip extends StatelessWidget {
  const ReceiptChip({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.backgroundApp,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _open(url),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 5, 11, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ZeusIcon(ZeusIcons.download, size: 13),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context).receipt,
              style: ZeusTextStyles.captionSmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
