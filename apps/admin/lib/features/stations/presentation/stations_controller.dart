import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/stations_socket.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_core/zeus_core.dart';

final stationsProvider =
    AsyncNotifierProvider<StationsController, List<AdminStation>>(
      StationsController.new,
    );

/// `GET /admin/stations`, then live statuses from WS `/v1/ws/stations`: an
/// event carries a `StationSummary`, so only the live fields (online,
/// connectors) are replaced by `id`; tariff and owner stay. An unknown `id`
/// waits for the next reload. Every socket (re)connect reloads the list.
class StationsController extends AsyncNotifier<List<AdminStation>> {
  @override
  Future<List<AdminStation>> build() {
    final socket = ref.watch(stationsSocketProvider);
    if (socket != null) {
      final subs = [
        socket.events.listen(_onEvent),
        socket.ready.listen((_) => unawaited(_reload())),
      ];
      ref.onDispose(() {
        for (final sub in subs) {
          unawaited(sub.cancel());
        }
      });
    }
    return ref.watch(stationsRepositoryProvider).list();
  }

  void _onEvent(Map<String, dynamic> msg) {
    final list = state.valueOrNull;
    if (msg['type'] != 'station.status' || list == null) return;
    final StationLive live;
    try {
      live = liveFromJson(msg['station']);
    } on Object {
      return; // a malformed event must not break the list
    }
    final i = list.indexWhere((s) => s.id == live.id);
    if (i < 0) return;
    state = AsyncData([...list]..[i] = list[i].withLive(live));
  }

  /// «Вкл»: the row takes the server's answer; a failure is the caller's.
  Future<void> setEnabled(String id, {required bool enabled}) async => _put(
    await ref.read(stationsRepositoryProvider).setEnabled(id, enabled: enabled),
  );

  /// The form; [id] null — a new station. Answers its id.
  Future<String> save(String? id, StationDraft draft) async {
    try {
      final s = await ref.read(stationsRepositoryProvider).save(id, draft);
      _put(s);
      // The server knows the place of a new row.
      if (id == null) unawaited(_reload());
      return s.id;
    } on AppFailure {
      // A cut request could have been saved.
      unawaited(_reload());
      rethrow;
    }
  }

  /// «Изменить цену» in the settings; a failure reloads — a cut request
  /// could have been saved — and is the caller's.
  Future<void> setPrice(Set<String> ids, int pricePerKwh) async {
    try {
      final changed = await ref
          .read(stationsRepositoryProvider)
          .setPrice(ids, pricePerKwh);
      changed.forEach(_put);
    } on AppFailure {
      unawaited(_reload());
      rethrow;
    }
  }

  Future<void> addPhoto(String id, PickedFile file) async =>
      _put(await ref.read(stationsRepositoryProvider).addPhoto(id, file));

  Future<void> deletePhoto(String id, String url) async {
    final repository = ref.read(stationsRepositoryProvider);
    await repository.deletePhoto(id, url);
    _put(await repository.get(id));
  }

  void _put(AdminStation s) {
    final list = state.valueOrNull;
    if (list == null) return;
    final i = list.indexWhere((e) => e.id == s.id);
    state = AsyncData(i < 0 ? [...list, s] : ([...list]..[i] = s));
  }

  Future<void> _reload() async {
    try {
      state = AsyncData(await ref.read(stationsRepositoryProvider).list());
    } on AppFailure {
      // Keep the last list; the next reconnect tries again.
    }
  }
}

/// Topbar search, the status tab (null — «Все»), the filter panel and the
/// 0-based page; they reset when the stations screen closes (the search
/// field remounts empty).
final AutoDisposeStateProvider<String> stationsSearchProvider =
    StateProvider.autoDispose((ref) => '');
final AutoDisposeStateProvider<StationState?> stationsTabProvider =
    StateProvider.autoDispose((ref) => null);
final AutoDisposeStateProvider<StationFilter> stationsFilterProvider =
    StateProvider.autoDispose((ref) => const StationFilter());
final AutoDisposeStateProvider<int> stationsPageIndexProvider =
    StateProvider.autoDispose((ref) => 0);

/// Ids with a reset in flight: their «Перезагрузить» is disabled.
final resettingProvider = StateProvider<Set<String>>((ref) => const {});

/// Ids with a «Вкл» switch in flight: taps on them are ignored.
final togglingProvider = StateProvider<Set<String>>((ref) => const {});

final AutoDisposeProvider<AsyncValue<StationsPage>> stationsPageProvider =
    Provider.autoDispose(
      (ref) => ref
          .watch(stationsProvider)
          .whenData(
            (all) => StationsPage.of(
              all,
              search: ref.watch(stationsSearchProvider),
              tab: ref.watch(stationsTabProvider),
              filter: ref.watch(stationsFilterProvider),
              page: ref.watch(stationsPageIndexProvider),
            ),
          ),
    );
