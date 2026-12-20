import 'dart:typed_data';

/// What the admin keeps about a partner.
class PartnerProfile {
  const PartnerProfile({
    required this.name,
    required this.details,
    required this.stations,
    required this.ratesBp,
  });

  /// Company name; set apart from [details] too («Редактировать»).
  final String? name;

  /// Null — not filled in yet.
  final PartnerDetails? details;
  final int stations;

  /// Different share rates of the stations, basis points, ascending.
  final List<int> ratesBp;
}

/// Company, bank account and contract: saved all together.
class PartnerDetails {
  const PartnerDetails({
    required this.company,
    required this.taxId,
    required this.contactName,
    required this.email,
    required this.bankName,
    required this.bankAccount,
    required this.contractNumber,
    required this.contractFrom,
    required this.contractTo,
  });

  final String company;
  final String taxId;
  final String? contactName;
  final String? email;
  final String bankName;
  final String bankAccount;
  final String contractNumber;

  /// Calendar days.
  final DateTime contractFrom;

  /// Null — open-ended.
  final DateTime? contractTo;

  /// BIN (Kazakhstan, 12 digits) or INN (Kyrgyzstan, 14).
  static bool validTaxId(String s) => RegExp(r'^(\d{12}|\d{14})$').hasMatch(s);

  static bool validAccount(String s) => RegExp(r'^[A-Z0-9]{8,34}$').hasMatch(s);

  static bool validEmail(String s) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(s);

  /// «kz12 3456…» as pasted from a document → as the contract wants it.
  static String account(String typed) =>
      typed.replaceAll(RegExp(r'\s'), '').toUpperCase();
}

/// A PDF the partner downloads in the app.
class PartnerDocument {
  const PartnerDocument({
    required this.id,
    required this.title,
    required this.sizeBytes,
    required this.createdAt,
  });

  final String id;
  final String title;
  final int sizeBytes;

  /// Almaty time.
  final DateTime createdAt;
}

/// A file chosen on the admin's computer.
typedef PickedFile = ({String name, Uint8List bytes});
