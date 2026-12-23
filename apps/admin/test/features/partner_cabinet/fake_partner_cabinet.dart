import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/partner_cabinet/data/partner_cabinet_repository.dart';
import 'package:zeus_admin/features/partner_cabinet/domain/partner_cabinet.dart';
import 'package:zeus_core/zeus_core.dart';

/// Two stations, one offline; November closed; one payout. [calls] records
/// `partnerId period`.
class FakePartnerCabinet implements PartnerCabinetRepository {
  final calls = <String>[];
  AppFailure? failure;
  String? closedMonth = '2026-11';

  @override
  Future<PartnerCabinet> load(String partnerId, CabinetPeriod period) async {
    calls.add('$partnerId ${period.name}');
    if (failure case final f?) throw f;
    return PartnerCabinet(
      summary: CabinetSummary(
        revenue: 1500000,
        sessions: 2,
        energyWh: 15000,
        closedMonth: closedMonth,
        partnerShare: closedMonth == null ? 0 : 4000000,
        owed: 3990000,
        online: 1,
        total: 2,
      ),
      stations: const [
        CabinetStation(
          id: 's1',
          number: 'ZEUS #1',
          address: 'пр. Абая, 1',
          online: true,
          enabled: true,
          revenue: 1000000,
          sessions: 1,
          energyWh: 10000,
        ),
        CabinetStation(
          id: 's2',
          number: 'ZEUS #2',
          address: 'пр. Абая, 2',
          online: false,
          enabled: true,
          revenue: 500000,
          sessions: 1,
          energyWh: 5000,
        ),
      ],
      payouts: [
        Payout(
          amount: 10000,
          reference: '42',
          paidOn: DateTime.utc(2026, 12, 3),
        ),
      ],
    );
  }
}
