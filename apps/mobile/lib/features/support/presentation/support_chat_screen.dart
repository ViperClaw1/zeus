import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/widgets/failure_view.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/features/support/presentation/support_controller.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/chat_cards.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/chat_header.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/chat_input.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/chat_thread.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/delete_confirm.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Picks a photo; null — cancelled. A test swaps it for canned bytes.
typedef PhotoPicker = Future<XFile?> Function();

Future<XFile?> _gallery() =>
    // ~2 MP JPEG stays well under the 5 MB limit of the API.
    ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      imageQuality: 85,
    );

/// «Чат с поддержкой» (Figma 219:7686, spec support-chat) — the same for
/// clients (`/client/support`) and partners (`/partner/support`).
class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({this.pickPhoto = _gallery, super.key});

  final PhotoPicker pickPhoto;

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  /// The draft lives as long as the screen; a failed message keeps its text
  /// in the message itself.
  final _draft = TextEditingController();

  /// Unfocus through it, not through FocusScope.of(context): the scope would
  /// remember the field and reopen the keyboard when a sheet closes.
  final _focus = FocusNode();

  /// The own message being edited; the draft waits in [_keptDraft].
  SupportMessage? _editing;
  String _keptDraft = '';

  SupportController get _chat => ref.read(supportChatProvider.notifier);

  @override
  void dispose() {
    _draft.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    final edited = _editing;
    if (edited == null) {
      _draft.clear();
      unawaited(_chat.send(text: text));
      return;
    }
    _stopEditing();
    _focus.unfocus();
    if (text != edited.text) {
      unawaited(_guard(() => _chat.edit(edited.id, text)));
    }
  }

  /// The text goes to the input and the keyboard opens.
  void _edit(SupportMessage m) {
    setState(() {
      if (_editing == null) _keptDraft = _draft.text;
      _editing = m;
    });
    _draft.value = TextEditingValue(
      text: m.text!,
      selection: TextSelection.collapsed(offset: m.text!.length),
    );
    _focus.requestFocus();
  }

  Future<void> _delete(SupportMessage m) async {
    _focus.unfocus();
    if (!await confirmDelete(context) || !mounted) return;
    if (_editing?.id == m.id) _stopEditing();
    await _guard(() => _chat.delete(m.id));
  }

  void _stopEditing() {
    if (_editing == null) return;
    setState(() => _editing = null);
    _draft.text = _keptDraft;
  }

  /// The keyboard goes first: iOS brings it back by itself after the gallery
  /// if the field was still active, but no longer connected to Flutter — it
  /// stays over the next screens and typing does nothing.
  Future<void> _attach() async {
    _focus.unfocus();
    // The focus change and «hide the keyboard» are sent by the end of a frame.
    await WidgetsBinding.instance.endOfFrame;
    final bytes = await (await widget.pickPhoto())?.readAsBytes();
    if (bytes == null || !mounted) return;
    await _chat.send(photo: bytes);
  }

  /// Close, rate, edit and delete fail rarely; a snackbar is enough.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AppFailure catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message(l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(supportChatProvider);
    final data = chat.valueOrNull;
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ChatHeader(),
              const SizedBox(height: 20),
              if (data?.offline ?? false) ...[
                const OfflineBanner(),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: switch (chat) {
                  AsyncData(:final value) => ChatThread(
                    chat: value,
                    actions: _actions(),
                  ),
                  AsyncError(:final error) => FailureView(
                    error: error,
                    onRetry: () => ref.invalidate(supportChatProvider),
                  ),
                  _ => const Center(child: CircularProgressIndicator()),
                },
              ),
              if (data != null) ...[const SizedBox(height: 20), _bottom(data)],
            ],
          ),
        ),
      ),
    );
  }

  ThreadActions _actions() => ThreadActions(
    onTopic: (topic, label) => unawaited(_chat.chooseTopic(topic, label)),
    onRetry: (clientId) => unawaited(_chat.retry(clientId)),
    onCancelQueue: () => unawaited(_guard(_chat.close)),
    onRate: (rating) => _guard(() => _chat.rate(rating)),
    onEdit: _edit,
    onDelete: (m) => unawaited(_delete(m)),
  );

  /// Closed — «Задать новый вопрос»; else the input, with quick replies under
  /// an operator's answer.
  Widget _bottom(SupportChat chat) {
    final l10n = AppLocalizations.of(context);
    if (chat.ticket?.closed ?? false) {
      return ZeusButton(
        label: l10n.supportNewQuestion,
        onPressed: () {
          _stopEditing(); // the ticket closed while editing
          _chat.newQuestion();
        },
      );
    }
    final answered =
        chat.messages.firstOrNull?.author == MessageAuthor.operator;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (answered) ...[
          QuickReplies(
            onDone: () => unawaited(_guard(_chat.close)),
            onNotHelped: () =>
                unawaited(_chat.send(text: l10n.supportQuickNotHelped)),
          ),
          const SizedBox(height: 20),
        ],
        ChatInput(
          controller: _draft,
          focusNode: _focus,
          onSend: _send,
          onAttach: () => unawaited(_attach()),
          onTyping: _chat.typing,
          editing: _editing?.text,
          onCancelEdit: _stopEditing,
        ),
      ],
    );
  }
}
