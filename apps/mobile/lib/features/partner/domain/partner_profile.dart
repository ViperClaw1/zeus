/// `GET /partner/profile`: null fields — not filled in by the admin yet.
class PartnerProfile {
  const PartnerProfile({
    required this.phone,
    required this.stationsTotal,
    required this.ratesBp,
    this.name,
    this.taxId,
    this.contactName,
    this.email,
    this.bankName,
    this.bankAccount,
    this.contractNumber,
    this.contractFrom,
    this.contractTo,
  });

  final String phone;
  final int stationsTotal;

  /// Different rates of the stations, ascending; basis points.
  final List<int> ratesBp;
  final String? name;
  final String? taxId;
  final String? contactName;
  final String? email;
  final String? bankName;

  /// Masked by the server: «•••• 4417».
  final String? bankAccount;
  final String? contractNumber;
  final DateTime? contractFrom;

  /// The last day; null — open-ended.
  final DateTime? contractTo;

  /// «ЭП» for «ТОО «Энерджи Плюс»»: of the quoted part, without the legal
  /// form.
  String get initials {
    final text = name ?? '';
    final quoted = RegExp('[«"“](.+?)[»"”]').firstMatch(text)?[1] ?? text;
    return quoted
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
  }
}

class PartnerDocument {
  const PartnerDocument({
    required this.id,
    required this.title,
    required this.sizeBytes,
  });

  final String id;
  final String title;
  final int sizeBytes;

  /// The title may hold «№ 18/07-24»: such signs can't be in a file name.
  String get fileName =>
      '${title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-').trim()}.pdf';
}
