/// Action groups the server filters by (`action` of `GET /admin/audit`).
const auditGroups = [
  'station',
  'connector',
  'user',
  'partner',
  'document',
  'opex',
  'month',
  'payout',
  'refund',
];

/// One record of the audit log (`AuditRecord`).
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.at,
    required this.action,
    required this.actorId,
    required this.actorName,
    required this.entityId,
    required this.entityName,
    required this.before,
    required this.after,
  });

  final String id;

  /// Almaty wall time.
  final DateTime at;

  /// `station.tariff`; an unknown one is shown as is.
  final String action;
  final String actorId;

  /// Name, else the phone; null — the account is deleted.
  final String? actorName;
  final String entityId;

  /// Null — the object is deleted.
  final String? entityName;
  final Map<String, Object?>? before;
  final Map<String, Object?>? after;

  /// Fields that differ, one nested level flattened (`tariff.pricePerKwh`):
  /// `(field, before, after)`, null — absent on that side.
  List<(String, Object?, Object?)> get changes {
    final was = _flat(before);
    final now = _flat(after);
    return [
      for (final key in {...was.keys, ...now.keys})
        if ('${was[key]}' != '${now[key]}') (key, was[key], now[key]),
    ];
  }

  static Map<String, Object?> _flat(Map<String, Object?>? m) => {
    for (final MapEntry(:key, :value) in (m ?? const {}).entries)
      if (value is Map)
        for (final MapEntry(key: k, value: v) in value.entries) '$key.$k': v
      else
        key: value,
  };
}

/// Filters combine; null — not narrowed. Names are only for the chips.
class AuditFilter {
  const AuditFilter({
    this.group,
    this.actorId,
    this.actorName,
    this.entityId,
    this.entityName,
    this.from,
    this.to,
  });

  final String? group;
  final String? actorId;
  final String? actorName;
  final String? entityId;
  final String? entityName;

  /// Almaty days, both inclusive.
  final DateTime? from;
  final DateTime? to;

  AuditFilter withGroup(String? group) => AuditFilter(
    group: group,
    actorId: actorId,
    actorName: actorName,
    entityId: entityId,
    entityName: entityName,
    from: from,
    to: to,
  );

  AuditFilter withActor(String? id, String? name) => AuditFilter(
    group: group,
    actorId: id,
    actorName: name,
    entityId: entityId,
    entityName: entityName,
    from: from,
    to: to,
  );

  AuditFilter withEntity(String? id, String? name) => AuditFilter(
    group: group,
    actorId: actorId,
    actorName: actorName,
    entityId: id,
    entityName: name,
    from: from,
    to: to,
  );

  AuditFilter withDays(DateTime? from, DateTime? to) => AuditFilter(
    group: group,
    actorId: actorId,
    actorName: actorName,
    entityId: entityId,
    entityName: entityName,
    from: from,
    to: to,
  );
}

/// Loaded pages; `next` null — the end.
typedef AuditPage = ({List<AuditEntry> items, String? next});
