import 'package:zeus_core/zeus_core.dart';

/// A row of the users list; money in tiyn.
class AdminUser {
  const AdminUser({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    required this.balance,
    required this.sessions,
    required this.createdAt,
    required this.blocked,
    required this.charging,
  });

  final String id;
  final String phone;
  final String? name;
  final Role role;

  /// Client — the wallet, partner — owed; nothing for the rest.
  final int balance;

  /// Finished charges of a client.
  final int sessions;

  /// Almaty time.
  final DateTime createdAt;
  final bool blocked;
  final bool charging;

  /// The name, or the phone while there is none.
  String get title => name ?? formatPhone(phone);

  bool get hasMoney => role == Role.client || role == Role.partner;
}

/// One page and the totals; [counts] and [clientBalances] ignore the filter.
class UsersPage {
  const UsersPage({
    required this.items,
    required this.total,
    required this.counts,
    required this.clientBalances,
  });

  final List<AdminUser> items;

  /// Found by the filter, on all pages.
  final int total;
  final Map<Role, int> counts;
  final int clientBalances;

  int get accounts => counts.values.fold(0, (a, b) => a + b);

  /// Average client wallet; null without clients.
  int? get averageBalance => switch (counts[Role.client] ?? 0) {
    0 => null,
    final n => clientBalances ~/ n,
  };
}
