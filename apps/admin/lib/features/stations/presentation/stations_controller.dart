import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/stations_socket.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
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
  Future<void> setEnabled(String id, {required bool enabled}) async {
    final s = await ref
        .read(stationsRepositoryProvider)
        .setEnabled(id, enabled: enabled);
    final list = state.valueOrNull;
    final i = list?.indexWhere((e) => e.id == id) ?? -1;
    if (i < 0) return;
    state = AsyncData([...list!]..[i] = s);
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
