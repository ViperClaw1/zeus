import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/partner_cabinet/data/partner_cabinet_repository.dart';
import 'package:zeus_admin/features/partner_cabinet/domain/partner_cabinet.dart';

/// День / Неделя / Месяц; «День» as the partner's home opens.
final AutoDisposeStateProvider<CabinetPeriod> cabinetPeriodProvider =
    StateProvider.autoDispose((ref) => CabinetPeriod.day);

/// The cabinet of a partner for the chosen period.
final AutoDisposeFutureProviderFamily<PartnerCabinet, String>
partnerCabinetProvider = FutureProvider.autoDispose.family(
  (ref, partnerId) => ref
      .watch(partnerCabinetRepositoryProvider)
      .load(partnerId, ref.watch(cabinetPeriodProvider)),
);
