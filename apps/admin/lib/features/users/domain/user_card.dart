import 'package:zeus_admin/features/users/domain/admin_user.dart';

/// The user and all-time totals of their charges; money in tiyn.
class UserCard {
  const UserCard({
    required this.user,
    required this.energyWh,
    required this.spent,
    required this.active,
  });

  final AdminUser user;
  final int energyWh;
  final int spent;

  /// The charge running now.
  final UserCharge? active;
}

enum ChargeState { active, completed, interrupted }

/// A charge of the history; times are Almaty's, cost in tiyn.
class UserCharge {
  const UserCharge({
    required this.id,
    required this.stationId,
    required this.connectorId,
    required this.startedAt,
    required this.endedAt,
    required this.energyWh,
    required this.cost,
    required this.socPercent,
    required this.state,
  });

  final String id;
  final String stationId;
  final String connectorId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int energyWh;
  final int cost;

  /// Only when the station sends it.
  final int? socPercent;
  final ChargeState state;
}

/// Loaded charges, new first, and the cursor of the next page.
typedef UserCharges = ({List<UserCharge> items, String? next});
