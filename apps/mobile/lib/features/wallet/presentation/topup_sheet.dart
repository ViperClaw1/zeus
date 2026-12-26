import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/live_balance.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';
import 'package:zeus_mobile/features/wallet/presentation/topup_controller.dart';
import 'package:zeus_mobile/features/wallet/presentation/widgets/payment_method_row.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// `/client/topup` as a bottom sheet over the screen it was opened from, so
/// every «Пополнить» keeps its plain `context.push('/client/topup')`.
class TopupSheetPage extends Page<void> {
  const TopupSheetPage({super.key});

  @override
  Route<void> createRoute(BuildContext context) => ModalBottomSheetRoute<void>(
    settings: this,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: ZeusColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const TopupSheet(),
  );
}

/// «Пополнить баланс» (Figma 146:17518): balance, amount in whole tenge, then
/// a tap on a saved card pays with it, «Добавить способ оплаты» pays with a
/// new card and saves it. Paid → the sheet closes with a snackbar.
class TopupSheet extends ConsumerStatefulWidget {
  const TopupSheet({super.key});

  @override
  ConsumerState<TopupSheet> createState() => _TopupSheetState();
}

class _TopupSheetState extends ConsumerState<TopupSheet> {
  final _amount = TextEditingController();

  /// Card id being paid, `''` for a new card; for the row spinner.
  String? _paying;

  /// Tiyn, or null while the field is not a valid amount.
  int? get _tiyn {
    final tenge = int.tryParse(_amount.text);
    final tiyn = tenge == null ? null : tenge * 100;
    return tiyn != null && tiyn >= topupMin && tiyn <= topupMax ? tiyn : null;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _pay(String? cardId) {
    final tiyn = _tiyn;
    if (tiyn == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _paying = cardId ?? '');
    ref
        .read(topupProvider.notifier)
        .pay(tiyn, cardId: cardId, saveCard: cardId == null);
  }

  void _onResult(AsyncValue<Topup?>? _, AsyncValue<Topup?> next) {
    if (next.isLoading) return;
    setState(() => _paying = null);
    if (next.valueOrNull case Topup(
      status: TopupStatus.succeeded,
      :final amount,
    )) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.topupDone(formatTenge(amount)))),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(topupProvider, _onResult);
    final l10n = AppLocalizations.of(context);
    final balance = ref.watch(liveBalanceProvider);
    final enabled = _tiyn != null && _paying == null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        // + system navigation bar (Android buttons); 0 while the keyboard is up.
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Handle(),
            const SizedBox(height: 16),
            Text(l10n.topupTitle, style: ZeusTextStyles.heading2),
            const SizedBox(height: 16),
            _Balance(tiyn: balance),
            const SizedBox(height: 24),
            _AmountField(controller: _amount, onChanged: () => setState(() {})),
            const SizedBox(height: 24),
            Text(
              l10n.topupChooseMethod,
              textAlign: TextAlign.center,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _Methods(paying: _paying, onPay: enabled ? _pay : null),
            _Outcome(state: ref.watch(topupProvider)),
          ],
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 72.5,
      height: 3,
      decoration: BoxDecoration(
        color: ZeusColors.borderDefault,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

/// «24 235 ₸ / Текущий баланс»; «—» until it loads.
class _Balance extends StatelessWidget {
  const _Balance({required this.tiyn});

  final int? tiyn;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        tiyn == null ? '—' : formatTenge(tiyn!),
        style: ZeusTextStyles.balance,
      ),
      const SizedBox(height: 4),
      Text(
        AppLocalizations.of(context).topupCurrentBalance,
        style: ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary),
      ),
    ],
  );
}

/// Whole tenge, digits only; out of 100–200 000 ₸ → the range under it.
class _AmountField extends StatelessWidget {
  const _AmountField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: ZeusColors.borderDefault),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tenge = int.tryParse(controller.text);
    final outOfRange =
        tenge != null && (tenge * 100 < topupMin || tenge * 100 > topupMax);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      onChanged: (_) => onChanged(),
      style: ZeusTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: l10n.topupAmountHint,
        hintStyle: ZeusTextStyles.bodyLarge.copyWith(
          color: ZeusColors.textSecondary,
        ),
        suffixText: '₸',
        filled: true,
        fillColor: ZeusColors.surfaceInput,
        contentPadding: const EdgeInsets.all(18),
        border: _border,
        enabledBorder: _border,
        focusedBorder: _border,
        errorText: outOfRange
            ? l10n.topupAmountRange(
                formatTenge(topupMin),
                formatTenge(topupMax),
              )
            : null,
      ),
    );
  }
}

/// Saved cards, then «Добавить способ оплаты». [onPay] null — disabled.
class _Methods extends ConsumerWidget {
  const _Methods({required this.paying, required this.onPay});

  final String? paying;
  final void Function(String? cardId)? onPay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(savedCardsProvider);
    final pay = onPay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cards.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (cards.valueOrNull?.isEmpty ?? false)
          Text(
            AppLocalizations.of(context).topupNoCards,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        // A failed list only hides saved cards: a new card still works.
        for (final card in cards.valueOrNull ?? const <SavedCard>[]) ...[
          PaymentMethodRow(
            card: card,
            busy: paying == card.id,
            onTap: pay == null ? null : () => pay(card.id),
          ),
          const SizedBox(height: 6),
        ],
        AddMethodRow(
          busy: paying == '',
          onTap: pay == null ? null : () => pay(null),
        ),
      ],
    );
  }
}

/// Declined, still pending or an error — under the methods, until the next tap.
class _Outcome extends StatelessWidget {
  const _Outcome({required this.state});

  final AsyncValue<Topup?> state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (state) {
      AsyncLoading() => null,
      AsyncError(:final error) => AppFailure.from(error).message(l10n),
      AsyncData(value: Topup(status: TopupStatus.failed)) => l10n.topupDeclined,
      AsyncData(value: Topup(status: TopupStatus.pending)) => l10n.topupPending,
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: ZeusTextStyles.body.copyWith(color: ZeusColors.statusError),
      ),
    );
  }
}
