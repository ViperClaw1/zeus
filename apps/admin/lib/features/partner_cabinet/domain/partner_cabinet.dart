import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';

/// The partner's periods (`/partner/dashboard`): Almaty time, up to now.
enum CabinetPeriod { day, week, month }

/// `PartnerDashboard`: period numbers are preliminary; the share is the
/// latest closed month's.
class CabinetSummary {
  const CabinetSummary({
    required this.revenue,
    required this.sessions,
    required this.energyWh,
    required this.closedMonth,
    required this.partnerShare,
    required this.owed,
    required this.online,
    required this.total,
  });

  final int revenue;
  final int sessions;
  final int energyWh;

  /// `2026-11`; null — no month closed yet.
  final String? closedMonth;
  final int partnerShare;
  final int owed;
  final int online;
  final int total;
}

/// A station of the partner with its numbers for the period.
class CabinetStation {
  const CabinetStation({
    required this.id,
    required this.number,
    required this.address,
    required this.online,
    required this.enabled,
    required this.revenue,
    required this.sessions,
    required this.energyWh,
  });

  final String id;
  final String number;
  final String address;
  final bool online;
  final bool enabled;
  final int revenue;
  final int sessions;
  final int energyWh;
}

class PartnerCabinet {
  const PartnerCabinet({
    required this.summary,
    required this.stations,
    required this.payouts,
  });

  final CabinetSummary summary;
  final List<CabinetStation> stations;

  /// Newest first.
  final List<Payout> payouts;
}
