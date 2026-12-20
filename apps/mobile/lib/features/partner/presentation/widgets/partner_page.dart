import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/widgets/card_back_button.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Grey page of the cabinet (496:23244): the title, then [children] 12 apart,
/// built lazily. [back] — a pushed screen; a tab leaves room for the tab bar
/// (the shell reports its height as the bottom padding). Pulling down runs
/// [onRefresh]; its failure is a snackbar, what is shown stays.
class PartnerPage extends StatelessWidget {
  const PartnerPage({
    required this.title,
    required this.children,
    this.back = false,
    this.onRefresh,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final bool back;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final refresh = onRefresh;
    final list = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      itemCount: children.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => i == 0 ? _header() : children[i - 1],
    );
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        bottom: false,
        child: refresh == null
            ? list
            : RefreshIndicator(
                onRefresh: () => _refresh(context, refresh),
                child: list,
              ),
      ),
    );
  }

  Widget _header() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        if (back) ...[const CardBackButton(), const SizedBox(width: 12)],
        Expanded(child: Text(title, style: ZeusTextStyles.heading2)),
      ],
    ),
  );

  static Future<void> _refresh(
    BuildContext context,
    Future<void> Function() refresh,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await refresh();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l10n))));
    }
  }
}

/// [value] once loaded (also while it reloads), a spinner before, an error
/// with «Повторить» when there is nothing to show.
class Loaded<T> extends StatelessWidget {
  const Loaded({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError && !value.isLoading) {
      return ErrorView(
        message: AppFailure.from(value.error!).message(l10n),
        retryLabel: l10n.retry,
        onRetry: onRetry,
      );
    }
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// «Выплаты · Все» (496:23258): a heading between the cards; without
/// [onAction] the right part is only a number.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {this.action, this.onAction, super.key});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Expanded(child: Text(text, style: ZeusTextStyles.heading3)),
        if (action case final label?) TextLink(label, onTap: onAction),
      ],
    ),
  );
}

/// «Все» in the link colour.
class TextLink extends StatelessWidget {
  const TextLink(this.label, {required this.onTap, super.key});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Text(
        label,
        style: ZeusTextStyles.label.copyWith(color: ZeusColors.actionLink),
      ),
    ),
  );
}
