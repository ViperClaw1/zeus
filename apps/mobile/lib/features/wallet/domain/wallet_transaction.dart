/// `WalletTransaction.type` in the API.
enum WalletTransactionType { topup, charging, refund, adjustment }

/// A top-up method (`WalletTransaction.method`).
enum TopupMethod { kaspi, card }

/// One line of the wallet history (`GET /wallet/transactions`): a change of
/// the client's money. Holds are not in it; a finished session is one
/// `charging` line for what it cost.
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
    this.sessionId,
    this.method,
    this.receiptUrl,
  });

  final String id;
  final WalletTransactionType type;

  /// Tiyn with a sign: plus tops up, minus spends.
  final int amount;
  final DateTime createdAt;

  /// The session, for `charging`.
  final String? sessionId;

  /// For `topup`.
  final TopupMethod? method;

  /// Fiscal receipt, for `charging`; `null` until it is issued.
  final String? receiptUrl;
}
