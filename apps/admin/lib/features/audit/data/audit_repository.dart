import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => AuditRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// `GET /admin/audit`, newest first, 50 a page.
class AuditRepository {
  AuditRepository(this._api);

  final api.AdminApi _api;

  Future<AuditPage> page(AuditFilter f, {String? cursor}) async {
    try {
      final res = (await _api.listAuditLog(
        action: f.group,
        actorId: f.actorId,
        entityId: f.entityId,
        from: f.from,
        to: f.to,
        cursor: cursor,
      )).data!;
      return (
        items: [for (final r in res.items) _entry(r)],
        next: res.nextCursor,
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  static AuditEntry _entry(api.AuditRecord r) => AuditEntry(
    id: r.id,
    at: almatyTime(r.createdAt),
    action: r.action,
    actorId: r.actorId,
    actorName: switch (r.actor) {
      null => null,
      final a => a.name ?? formatPhone(a.phone),
    },
    entityId: r.entityId,
    entityName: r.entityName,
    before: r.before,
    after: r.after,
  );
}
