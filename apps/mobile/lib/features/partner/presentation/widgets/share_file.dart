import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/partner/data/file_sharer.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// Downloads a file and opens the system sheet from the widget of [context];
/// a failure is a snackbar.
Future<void> shareFile(
  BuildContext context,
  WidgetRef ref, {
  required Future<Uint8List> Function() load,
  required String name,
  required String mimeType,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final share = ref.read(fileSharerProvider);
  try {
    final bytes = await load();
    if (!context.mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    await share(
      bytes,
      name: name,
      mimeType: mimeType,
      origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    );
  } on Object catch (e) {
    final message = AppFailure.from(e).message(l10n);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
