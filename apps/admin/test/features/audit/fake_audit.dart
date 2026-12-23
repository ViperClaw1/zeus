import 'package:zeus_admin/features/audit/data/audit_repository.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';
import 'package:zeus_core/zeus_core.dart';

/// [entries] by [pageSize], filtered like the server by group, actor and
/// object; [calls] records `group actor entity from to cursor`.
class FakeAudit implements AuditRepository {
  FakeAudit([List<AuditEntry>? entries]) : entries = entries ?? [anEntry()];

  List<AuditEntry> entries;
  final calls = <String>[];
  AppFailure? failure;
  static const pageSize = 2;

  @override
  Future<AuditPage> page(AuditFilter f, {String? cursor}) async {
    calls.add(
      '${f.group} ${f.actorId} ${f.entityId} ${f.from} ${f.to} $cursor',
    );
    if (failure case final e?) throw e;
    final found = [
      for (final e in entries)
        if ((f.group == null || e.action.startsWith('${f.group}.')) &&
            (f.actorId == null || e.actorId == f.actorId) &&
            (f.entityId == null || e.entityId == f.entityId))
          e,
    ];
    final from = cursor == null
        ? 0
        : found.indexWhere((e) => e.id == cursor) + 1;
    final items = found.skip(from).take(pageSize).toList();
    final more = found.length > from + pageSize;
    return (items: items, next: more ? items.last.id : null);
  }
}

/// Rin changed the price of ZEUS #24 from 19 to 20 ₸ on 5.12.2026 at 14:30.
AuditEntry anEntry({
  String id = 'a1',
  String action = 'station.tariff',
  String actorId = 'admin1',
  String? actorName = 'Rin',
  String entityId = 's1',
  String? entityName = 'ZEUS #24',
  Map<String, Object?>? before = const {'pricePerKwh': 1900},
  Map<String, Object?>? after = const {'pricePerKwh': 2000},
}) => AuditEntry(
  id: id,
  at: DateTime.utc(2026, 12, 5, 14, 30),
  action: action,
  actorId: actorId,
  actorName: actorName,
  entityId: entityId,
  entityName: entityName,
  before: before,
  after: after,
);
