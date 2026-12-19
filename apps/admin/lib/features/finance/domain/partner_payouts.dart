/// A partner the finance section can pay: the owner of at least one station.
class PayoutPartner {
  const PayoutPartner({
    required this.id,
    required this.name,
    required this.stations,
  });

  final String id;

  /// Company name, else the phone.
  final String name;
  final int stations;
}

/// A bank transfer accounting has made; [amount] in tiyn.
class Payout {
  const Payout({
    required this.amount,
    required this.reference,
    required this.paidOn,
  });

  final int amount;

  /// Number of the payment order, unique for the partner.
  final String reference;

  /// Calendar day.
  final DateTime paidOn;
}

/// `PartnerPayouts`: what ZEUS owes now and the transfers, newest first.
class PartnerPayouts {
  const PartnerPayouts({required this.owed, required this.items});

  final int owed;
  final List<Payout> items;
}

/// Where to pay (`PartnerProfile`); null — the admin has not filled it in.
class PartnerRequisites {
  const PartnerRequisites({
    required this.company,
    required this.taxId,
    required this.bankName,
    required this.bankAccount,
    required this.contractNumber,
  });

  final String? company;
  final String? taxId;
  final String? bankName;
  final String? bankAccount;
  final String? contractNumber;
}
