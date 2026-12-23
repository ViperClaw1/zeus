import 'package:zeus_admin/features/users/domain/user_card.dart';

/// Who charged: `title` is the name, else the phone.
typedef ChargeClient = ({String id, String title});

/// A charge on the station page: the charge and its client; null — the
/// account is deleted.
typedef StationCharge = ({UserCharge charge, ChargeClient? client});

/// Loaded charges, new first, and the cursor of the next page.
typedef StationCharges = ({List<StationCharge> items, String? next});
