/// `GET /partner/dashboard`. Money in tiyn.
class PartnerDashboard {
  const PartnerDashboard({
    required this.revenue,
    required this.sessions,
    required this.energyWh,
    required this.closedMonth,
    required this.partnerShare,
    required this.owed,
  });

  /// Of the asked period, like [sessions] and [energyWh].
  final int revenue;
  final int sessions;
  final int energyWh;

  /// The last closed month, [partnerShare] is for it; null — none yet.
  final DateTime? closedMonth;
  final int partnerShare;

  /// Accrued and not paid out yet.
  final int owed;
}

/// A closed month of one station. Money in tiyn.
class StationAccrual {
  const StationAccrual({
    required this.number,
    required this.month,
    required this.revenue,
    required this.opex,
    required this.shareBase,
    required this.rateBp,
    required this.share,
  });

  final String number;

  /// Its first day.
  final DateTime month;
  final int revenue;
  final List<({String item, int amount})> opex;
  final int shareBase;

  /// Basis points at the moment of closing.
  final int? rateBp;
  final int share;
}

/// A closed month of all the partner's stations.
class AccrualMonth {
  const AccrualMonth(this.month, this.stations);

  final DateTime month;
  final List<StationAccrual> stations;

  int get share => stations.fold(0, (sum, s) => sum + s.share);
  int get revenue => stations.fold(0, (sum, s) => sum + s.revenue);
  int get opex => stations.fold(
    0,
    (sum, s) => s.opex.fold(sum, (inner, o) => inner + o.amount),
  );
}

/// [accruals] by month, the order is kept (the API sends newest first).
List<AccrualMonth> accrualMonths(List<StationAccrual> accruals) {
  final byMonth = <DateTime, List<StationAccrual>>{};
  for (final a in accruals) {
    (byMonth[a.month] ??= []).add(a);
  }
  return [for (final e in byMonth.entries) AccrualMonth(e.key, e.value)];
}

class Payout {
  const Payout({
    required this.id,
    required this.amount,
    required this.reference,
    required this.paidOn,
  });

  final String id;

  /// Tiyn.
  final int amount;

  /// Payment order number.
  final String reference;
  final DateTime paidOn;
}

/// `GET /partner/payouts`, newest first.
class Payouts {
  const Payouts({required this.owed, required this.items});

  final int owed;
  final List<Payout> items;

  int get paid => items.fold(0, (sum, p) => sum + p.amount);
}
