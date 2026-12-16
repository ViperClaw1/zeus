import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';

/// The client's session still in progress, for the way back to it from home
/// after a restart: the first active one on the first page of `GET
/// /sessions` (newest first; the API has no status filter). An error is
/// `null`: home works without the card. The session screen refreshes it on
/// every status change.
final activeSessionProvider = FutureProvider<ChargingSession?>((ref) async {
  try {
    final page = await ref.watch(sessionsRepositoryProvider).history();
    return page.items.where((s) => s.active).firstOrNull;
  } on Object {
    return null;
  }
});
