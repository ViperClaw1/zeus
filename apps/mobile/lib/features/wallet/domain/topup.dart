/// `Topup.status`: `succeeded` — the money is already on the balance.
enum TopupStatus { pending, succeeded, failed }

/// A card top-up (`POST /wallet/topups`, spec wallet-payments).
class Topup {
  const Topup({
    required this.id,
    required this.status,
    required this.amount,
    this.failureCode,
  });

  final String id;
  final TopupStatus status;

  /// Tiyn.
  final int amount;

  /// Why the bank declined: `declined`, `insufficient_funds`…
  final String? failureCode;
}

/// `SavedCard.brand`.
enum CardBrand { visa, mastercard, unionpay, other }

/// A card saved at the acquirer: we only know the brand and the last 4 digits.
class SavedCard {
  const SavedCard({
    required this.id,
    required this.brand,
    required this.last4,
    this.bankName,
  });

  final String id;
  final CardBrand brand;
  final String last4;

  /// «Kaspi Gold», «Halyk Bonus» — if the acquirer tells it.
  final String? bankName;
}
