import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/pdf_picker.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/data/partners_repository.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/features/users/presentation/widgets/partner_requisites.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Never «0 МБ».
String _size(AppLocalizations l, int bytes) => l.documentSize(
  NumberFormat(
    '0.##',
    l.localeName,
  ).format(math.max(0.01, bytes / (1024 * 1024))),
);

/// PDFs the partner downloads in the app (partner-mode.md).
class PartnerDocumentsCard extends ConsumerWidget {
  const PartnerDocumentsCard({required this.partnerId, super.key});

  final String partnerId;

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ref.read(pdfPickerProvider)();
      if (file == null || !context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => _UploadDialog(partnerId: partnerId, file: file),
      );
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
    if (context.mounted) ref.invalidate(partnerDocumentsProvider(partnerId));
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    PartnerDocument d,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.trash,
      title: l.deleteDocumentTitle,
      message: l.deleteDocumentText(d.title),
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref
          .read(partnersRepositoryProvider)
          .deleteDocument(partnerId, d.id);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
    if (context.mounted) ref.invalidate(partnerDocumentsProvider(partnerId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return PartnerCard(
      title: l.documentsTitle,
      action: ZeusAdminButton(
        label: l.uploadPdf,
        icon: ZeusIcons.add,
        type: ZeusAdminButtonType.secondary,
        compact: true,
        onPressed: () => _upload(context, ref),
      ),
      child: switch (ref.watch(partnerDocumentsProvider(partnerId))) {
        AsyncValue(valueOrNull: final docs?) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (docs.isEmpty)
              Text(
                l.documentsEmpty,
                style: ZeusTextStyles.body.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            for (final d in docs)
              _DocumentRow(
                document: d,
                onDelete: () => _delete(context, ref, d),
              ),
          ],
        ),
        AsyncError(:final error) => ErrorView(
          message: AppFailure.from(error).message(l),
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(partnerDocumentsProvider(partnerId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.document, required this.onDelete});

  final PartnerDocument document;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = document;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          const ZeusIcon(ZeusIcons.receipt, color: ZeusColors.textSecondary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.title, style: ZeusTextStyles.label),
                Text(
                  '${_size(l, d.sizeBytes)} · ${l.dayDate(d.createdAt)}',
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ZeusAdminIconButton(
            icon: ZeusIcons.trash,
            tooltip: l.delete,
            danger: true,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// The partner sees the title, so it can differ from the file name.
class _UploadDialog extends ConsumerStatefulWidget {
  const _UploadDialog({required this.partnerId, required this.file});

  final String partnerId;
  final PickedFile file;

  @override
  ConsumerState<_UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends ConsumerState<_UploadDialog> {
  static const _max = 100;

  late final _title = TextEditingController(
    text: widget.file.name
        .replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '')
        .characters
        .take(_max)
        .toString(),
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = _title.text.trim();
    final file = widget.file;
    return UserDialog(
      width: 520,
      title: l.newDocument,
      subtitle: '${file.name} · ${_size(l, file.bytes.length)}',
      submitLabel: l.upload,
      onSubmit: title.isEmpty
          ? null
          : () => ref
                .read(partnersRepositoryProvider)
                .addDocument(widget.partnerId, title, file),
      child: LabeledField(
        label: l.documentName,
        child: AdminField(
          key: const Key('document-title'),
          controller: _title,
          hint: '',
          formatter: LengthLimitingTextInputFormatter(_max),
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }
}
