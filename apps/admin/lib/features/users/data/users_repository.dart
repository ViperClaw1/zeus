import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => UsersRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// Accounts of every role; every error leaves as [AppFailure].
class UsersRepository {
  UsersRepository(this._api);

  final api.AdminApi _api;

  /// [q] — a part of the phone or the name; empty — everyone.
  Future<UsersPage> list({
    required int offset,
    required int limit,
    Role? role,
    String q = '',
  }) => _guard(() async {
    final p = (await _api.listAdminUsers(
      role: role == null ? null : api.Role.values.byName(role.name),
      q: q.isEmpty ? null : q,
      offset: offset,
      limit: limit,
    )).data!;
    return UsersPage(
      items: [for (final u in p.items) _user(u)],
      total: p.total,
      counts: {
        Role.client: p.counts.client,
        Role.partner: p.counts.partner,
        Role.admin: p.counts.admin,
        Role.accountant: p.counts.accountant,
      },
      clientBalances: p.clientBalances,
    );
  });

  Future<UserCard> card(String id) => _guard(() async {
    final c = (await _api.getAdminUser(userId: id)).data!;
    final active = c.activeSession;
    return UserCard(
      user: AdminUser(
        id: c.id,
        phone: c.phone,
        name: c.name,
        role: Role.values.byName(c.role.name),
        balance: c.balance,
        sessions: c.sessions,
        createdAt: almatyTime(c.createdAt),
        blocked: c.blocked,
        charging: c.charging,
      ),
      energyWh: c.energyWh,
      spent: c.spent,
      active: active == null ? null : _charge(active),
    );
  });

  /// 20 charges after [cursor], new first.
  Future<UserCharges> charges(String id, {String? cursor}) => _guard(() async {
    final p = (await _api.listAdminUserSessions(
      userId: id,
      cursor: cursor,
    )).data!;
    return (
      items: [for (final s in p.items) _charge(s)],
      next: p.nextCursor,
    );
  });

  /// [phone] as in the contract (`parsePhone`); null [name] — not set.
  Future<void> create({
    required String phone,
    required Role role,
    String? name,
  }) => _guard(
    () => _api.createAdminUser(
      adminUserInput: api.AdminUserInput(
        phone: phone,
        role: api.Role.values.byName(role.name),
        name: name,
      ),
    ),
  );

  Future<void> update(
    String id, {
    required String? name,
    required bool blocked,
  }) => _guard(
    () => _api.updateAdminUser(
      userId: id,
      adminUserUpdate: api.AdminUserUpdate(name: name, blocked: blocked),
    ),
  );

  Future<void> delete(String id) =>
      _guard(() => _api.deleteAdminUser(userId: id));

  /// To the wallet (spec wallet-payments); [key] — one per attempt, so a
  /// retry after a network error refunds once.
  Future<void> refund(
    String sessionId, {
    required int amount,
    required String reason,
    required String key,
  }) => _guard(
    () => _api.createRefund(
      idempotencyKey: key,
      createRefundRequest: api.CreateRefundRequest(
        sessionId: sessionId,
        amount: amount,
        reason: reason,
      ),
    ),
  );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

AdminUser _user(api.AdminUser u) => AdminUser(
  id: u.id,
  phone: u.phone,
  name: u.name,
  role: Role.values.byName(u.role.name),
  balance: u.balance,
  sessions: u.sessions,
  createdAt: almatyTime(u.createdAt),
  blocked: u.blocked,
  charging: u.charging,
);

UserCharge _charge(api.ChargingSession s) => UserCharge(
  id: s.id,
  stationId: s.stationId,
  connectorId: s.connectorId,
  startedAt: almatyTime(s.startedAt),
  endedAt: switch (s.endedAt) {
    final at? => almatyTime(at),
    null => null,
  },
  energyWh: s.energyWh ?? 0,
  cost: s.cost ?? 0,
  socPercent: s.socPercent,
  refunded: s.refunded ?? 0,
  state: switch (s.status) {
    api.SessionStatus.completed => ChargeState.completed,
    api.SessionStatus.failed => ChargeState.interrupted,
    _ => ChargeState.active,
  },
);
