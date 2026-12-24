import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/app.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/app/file_picker.dart';
import 'package:zeus_admin/app/file_saver.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/stations_socket.dart';
import 'package:zeus_admin/app/support_socket.dart';
import 'package:zeus_admin/features/audit/data/audit_repository.dart';
import 'package:zeus_admin/features/auth/data/auth_repository.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/features/cameras/data/cameras_repository.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';
import 'package:zeus_admin/features/partner_cabinet/data/partner_cabinet_repository.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/support/data/support_repository.dart';
import 'package:zeus_admin/features/users/data/partners_repository.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_core/zeus_core.dart';

import 'features/audit/fake_audit.dart';
import 'features/cameras/fake_cameras.dart';
import 'features/partner_cabinet/fake_partner_cabinet.dart';
import 'features/support/fake_support.dart';
import 'stations_fakes.dart';

export 'features/audit/fake_audit.dart';
export 'features/cameras/fake_cameras.dart';
export 'features/partner_cabinet/fake_partner_cabinet.dart';
export 'features/support/fake_support.dart';
export 'stations_fakes.dart';

/// Scripted repository: set the next failure, read what was called.
class FakeAuthRepository implements AuthRepository {
  AppFailure? otpFailure;
  AppFailure? verifyFailure;
  Role role = Role.admin;
  final calls = <String>[];

  @override
  Future<void> requestOtp(String phone) async {
    calls.add('otp $phone');
    if (otpFailure case final f?) throw f;
  }

  @override
  Future<Role> verify(String phone, String code) async {
    calls.add('verify $phone $code');
    if (verifyFailure case final f?) throw f;
    return role;
  }

  @override
  Future<void> logout() async => calls.add('logout');
}

/// Scripted stats: [stats] answers by period, [failure] fails; [calls]
/// records `period date`.
class FakeFinanceRepository implements FinanceRepository {
  FakeFinanceRepository({NetworkStats Function(StatsPeriod period)? stats})
    : stats = stats ?? ((period) => networkStats(period: period));

  final NetworkStats Function(StatsPeriod period) stats;
  final calls = <String>[];
  AppFailure? failure;

  @override
  Future<NetworkStats> network(StatsPeriod period, DateTime? date) async {
    calls.add('${period.name} $date');
    if (failure case final f?) throw f;
    return stats(period);
  }

  /// [reports] records `from to` (dates); [reportFailure] fails them.
  final reports = <String>[];
  AppFailure? reportFailure;

  @override
  Future<Uint8List> report(DateTime from, DateTime to) async {
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    reports.add('${day(from)} ${day(to)}');
    if (reportFailure case final f?) throw f;
    return Uint8List.fromList([1, 2, 3]);
  }

  /// Any station's month: 600 000 ₸ of revenue, [opex] and [rateBp];
  /// [monthFailure] fails reading it, [changeFailure] — the changes.
  List<OpexItem> opex = [];
  int? rateBp = 5000;
  DateTime? closedAt;
  AppFailure? monthFailure;
  AppFailure? changeFailure;

  @override
  Future<StationMonth> month(String stationId, String month) async {
    calls.add('get $stationId $month');
    if (monthFailure case final f?) throw f;
    const revenue = 60000000;
    final total = opex.fold(0, (sum, o) => sum + o.amount);
    return StationMonth(
      revenue: revenue,
      opex: [...opex],
      opexTotal: total,
      shareBase: revenue - total,
      rateBp: rateBp,
      share: (revenue - total) * (rateBp ?? 0) ~/ 10000,
      closedAt: closedAt,
    );
  }

  @override
  Future<void> addOpex(
    String stationId,
    String month,
    String item,
    int amount,
  ) async {
    calls.add('add $stationId $month $item $amount');
    if (changeFailure case final f?) throw f;
    opex.add(OpexItem(id: 'new', item: item, amount: amount));
  }

  @override
  Future<void> deleteOpex(String stationId, String month, String opexId) async {
    calls.add('delete $stationId $month $opexId');
    if (changeFailure case final f?) throw f;
    opex.removeWhere((o) => o.id == opexId);
  }

  @override
  Future<void> closeMonth(String stationId, String month) async {
    calls.add('close $stationId $month');
    if (changeFailure case final f?) throw f;
    closedAt = DateTime.utc(2026, 12, 5);
  }

  /// One partner `p1` with two stations: [owed] goes down with each payout.
  int owed = 0;
  String? account;
  List<Payout> paid = [];

  @override
  Future<List<PayoutPartner>> partners() async => const [
    PayoutPartner(id: 'p1', name: 'ТОО Альфа', stations: 2),
  ];

  @override
  Future<PartnerPayouts> payouts(String partnerId) async {
    calls.add('payouts $partnerId');
    return PartnerPayouts(owed: owed, items: [...paid]);
  }

  @override
  Future<PartnerRequisites> requisites(String partnerId) async =>
      PartnerRequisites(
        company: 'ТОО Альфа',
        taxId: '123456789012',
        bankName: 'Kaspi Bank',
        bankAccount: account,
        contractNumber: '7',
      );

  @override
  Future<void> recordPayout(String partnerId, Payout p) async {
    calls.add('pay $partnerId ${p.amount} ${p.reference} ${p.paidOn}');
    if (changeFailure case final f?) throw f;
    owed -= p.amount;
    paid.insert(0, p);
  }
}

/// Requisites and documents of any partner; [failure] fails the changes.
class FakePartnersRepository implements PartnersRepository {
  PartnerDetails? details;
  List<PartnerDocument> docs = [];
  final calls = <String>[];
  AppFailure? failure;

  @override
  Future<PartnerProfile> profile(String id) async => PartnerProfile(
    name: details?.company ?? 'ТОО Альфа',
    details: details,
    stations: 2,
    ratesBp: const [4000, 5000],
  );

  @override
  Future<void> saveDetails(String id, PartnerDetails d) async {
    calls.add('save $id ${d.bankAccount} ${d.email} ${d.contractTo}');
    if (failure case final f?) throw f;
    details = d;
  }

  @override
  Future<List<PartnerDocument>> documents(String id) async => [...docs];

  @override
  Future<void> addDocument(String id, String title, PickedFile file) async {
    calls.add('add $id $title ${file.bytes.length}');
    if (failure case final f?) throw f;
    docs.insert(
      0,
      PartnerDocument(
        id: 'new',
        title: title,
        sizeBytes: file.bytes.length,
        createdAt: DateTime.utc(2026, 12, 20),
      ),
    );
  }

  @override
  Future<void> deleteDocument(String id, String documentId) async {
    calls.add('delete $id $documentId');
    if (failure case final f?) throw f;
    docs.removeWhere((d) => d.id == documentId);
  }
}

/// Accounts in memory: filters and pages like the server; [failure] fails the
/// changes, [listFailure] — the list; [calls] records both.
class FakeUsersRepository implements UsersRepository {
  FakeUsersRepository([List<AdminUser>? users]) : users = users ?? [user()];

  List<AdminUser> users;
  final calls = <String>[];
  AppFailure? failure;
  AppFailure? listFailure;

  @override
  Future<UsersPage> list({
    required int offset,
    required int limit,
    Role? role,
    String q = '',
  }) async {
    calls.add('list ${role?.name} "$q" $offset');
    if (listFailure case final f?) throw f;
    final found = [
      for (final u in users)
        if ((role == null || u.role == role) &&
            '${u.name} ${u.phone}'.contains(q))
          u,
    ];
    return UsersPage(
      items: found.skip(offset).take(limit).toList(),
      total: found.length,
      counts: {
        for (final r in Role.values) r: users.where((u) => u.role == r).length,
      },
      clientBalances: users
          .where((u) => u.role == Role.client)
          .fold(0, (sum, u) => sum + u.balance),
    );
  }

  /// The card's running charge, the history by [pageSize] and their failures.
  UserCharge? active;
  List<UserCharge> history = [];
  AppFailure? cardFailure;
  AppFailure? chargesFailure;
  static const pageSize = 2;

  @override
  Future<UserCard> card(String id) async {
    calls.add('card $id');
    if (cardFailure case final f?) throw f;
    return UserCard(
      user: users.firstWhere((u) => u.id == id),
      energyWh: 50000,
      spent: 600000,
      active: active,
    );
  }

  /// Fails [refund]; else the charge's `refunded` grows, as on the server.
  AppFailure? refundFailure;

  @override
  Future<void> refund(
    String sessionId, {
    required int amount,
    required String reason,
    required String key,
  }) async {
    calls.add('refund $sessionId $amount "$reason" $key');
    if (refundFailure case final f?) throw f;
    history = [
      for (final c in history)
        c.id != sessionId
            ? c
            : UserCharge(
                id: c.id,
                stationId: c.stationId,
                connectorId: c.connectorId,
                startedAt: c.startedAt,
                endedAt: c.endedAt,
                energyWh: c.energyWh,
                cost: c.cost,
                socPercent: c.socPercent,
                state: c.state,
                refunded: c.refunded + amount,
              ),
    ];
  }

  @override
  Future<UserCharges> charges(String id, {String? cursor}) async {
    calls.add('charges $id $cursor');
    if (chargesFailure case final f?) throw f;
    final from = cursor == null
        ? 0
        : history.indexWhere((c) => c.id == cursor) + 1;
    final items = history.skip(from).take(pageSize).toList();
    final more = history.length > from + pageSize;
    return (items: items, next: more ? items.last.id : null);
  }

  @override
  Future<void> create({
    required String phone,
    required Role role,
    String? name,
  }) async {
    calls.add('create $phone ${role.name} $name');
    if (failure case final f?) throw f;
    users = [user(id: 'new', phone: phone, role: role, name: name), ...users];
  }

  @override
  Future<void> update(
    String id, {
    required String? name,
    required bool blocked,
  }) async {
    calls.add('update $id $name $blocked');
    if (failure case final f?) throw f;
    users = [
      for (final u in users)
        u.id == id
            ? user(
                id: id,
                phone: u.phone,
                role: u.role,
                name: name,
                blocked: blocked,
              )
            : u,
    ];
  }

  @override
  Future<void> delete(String id) async {
    calls.add('delete $id');
    if (failure case final f?) throw f;
    users = [...users]..removeWhere((u) => u.id == id);
  }
}

/// 10 minutes on the station `s1`, 14:30 Almaty.
UserCharge charge(
  String id, {
  ChargeState state = ChargeState.completed,
  int cost = 12000,
}) => UserCharge(
  id: id,
  stationId: 's1',
  connectorId: 'c1',
  startedAt: DateTime.utc(2026, 12, 5, 14, 30),
  endedAt: state == ChargeState.active
      ? null
      : DateTime.utc(2026, 12, 5, 14, 40),
  energyWh: 1000,
  cost: cost,
  socPercent: 68,
  state: state,
);

AdminUser user({
  String id = 'u1',
  String phone = '+77001234567',
  String? name = 'Азамат Касымов',
  Role role = Role.client,
  int balance = 0,
  int sessions = 0,
  bool blocked = false,
  bool charging = false,
}) => AdminUser(
  id: id,
  phone: phone,
  name: name,
  role: role,
  balance: balance,
  sessions: sessions,
  createdAt: DateTime.utc(2026, 10, 14),
  blocked: blocked,
  charging: charging,
);

/// November 2026. [days] — revenue of each bar in thousands of ₸ (1 each by
/// default), [previous] — of the period before. Six stations: the first has
/// half of the revenue, the rest share the other half.
NetworkStats networkStats({
  StatsPeriod period = StatsPeriod.month,
  List<int>? days,
  int previous = 20,
}) {
  final bars = days ?? List.filled(30, 1);
  final total = bars.fold(0, (a, b) => a + b) * 100000;
  final from = DateTime.utc(2026, 11);
  StatsTotals totals(int revenue) => StatsTotals(
    revenue: revenue,
    energyWh: revenue ~/ 2,
    sessions: revenue ~/ 100000,
  );
  return NetworkStats(
    period: period,
    from: from,
    to: DateTime.utc(2026, 12),
    totals: totals(total),
    previous: totals(previous * 100000),
    series: [
      for (final (i, v) in bars.indexed)
        StatsBucket(
          from: period == StatsPeriod.day
              ? from.add(Duration(hours: i))
              : from.add(Duration(days: i)),
          revenue: v * 100000,
          sessions: v,
        ),
    ],
    stations: [
      for (var n = 1; n <= 6; n++)
        StationIncome(
          number: n,
          id: 's$n',
          address: 'пр. Абая, $n',
          revenue: n == 1 ? total ~/ 2 : total ~/ 10,
          energyWh: 46200,
          sessions: 3,
        ),
    ],
  );
}

/// The whole admin app, 1440×900 unless [size], with fake repositories and
/// no socket.
Future<ProviderContainer> pumpAdmin(
  WidgetTester tester, {
  required bool signedIn,
  Role role = Role.admin,
  FakeAuthRepository? auth,
  FakeStationsRepository? stations,
  FakeFinanceRepository? finance,
  FakeUsersRepository? users,
  FakePartnersRepository? partners,
  FakeSupport? support,
  FakeAudit? audit,
  FakePartnerCabinet? cabinet,
  FakeCameras? cameras,
  PickedFile? picked,
  FileSaver? saver,
  Size size = const Size(1440, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://localhost/v1'),
      ),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
      stationsRepositoryProvider.overrideWithValue(
        stations ?? FakeStationsRepository(),
      ),
      financeRepositoryProvider.overrideWithValue(
        finance ?? FakeFinanceRepository(),
      ),
      usersRepositoryProvider.overrideWithValue(users ?? FakeUsersRepository()),
      partnersRepositoryProvider.overrideWithValue(
        partners ?? FakePartnersRepository(),
      ),
      pdfPickerProvider.overrideWithValue(() async => picked),
      photoPickerProvider.overrideWithValue(() async => picked),
      camerasRepositoryProvider.overrideWithValue(cameras ?? FakeCameras()),
      fileSaverProvider.overrideWithValue(saver ?? (_, _, _) {}),
      stationsSocketProvider.overrideWithValue(null),
      supportRepositoryProvider.overrideWithValue(support ?? FakeSupport()),
      supportSocketProvider.overrideWith((ref, _) => null),
      auditRepositoryProvider.overrideWithValue(audit ?? FakeAudit()),
      partnerCabinetRepositoryProvider.overrideWithValue(
        cabinet ?? FakePartnerCabinet(),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionProvider.notifier).state = signedIn ? role : null;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const ZeusAdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
