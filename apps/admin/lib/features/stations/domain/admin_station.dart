/// Connector status as the CSMS reports it (`ConnectorStatus`).
enum ConnectorStatus {
  available,
  occupied,
  charging,
  faulted,
  unavailable,
  offline,
}

/// Station status in the admin list and its tabs; disjoint.
enum StationState { online, charging, offline, error }

/// What a `station.status` event carries for an admin row.
class StationLive {
  const StationLive({
    required this.id,
    required this.online,
    required this.availableConnectors,
    required this.totalConnectors,
    required this.connectors,
  });

  final String id;
  final bool online;
  final int availableConnectors;
  final int totalConnectors;
  final List<ConnectorStatus> connectors;
}

/// A row of the admin station list (`AdminStation`, fields the list shows).
class AdminStation {
  const AdminStation({
    required this.id,
    required this.number,
    required this.name,
    required this.address,
    required this.maxPowerKw,
    required this.pricePerKwh,
    required this.partnerId,
    required this.live,
  });

  final String id;
  final String number;
  final String name;
  final String? address;
  final int maxPowerKw;

  /// Tiyn per kWh.
  final int pricePerKwh;

  /// Null — a ZEUS station.
  final String? partnerId;
  final StationLive live;

  /// Offline wins; then any faulted connector; then any charging one.
  StationState get state {
    if (!live.online) return StationState.offline;
    if (live.connectors.contains(ConnectorStatus.faulted)) {
      return StationState.error;
    }
    if (live.connectors.contains(ConnectorStatus.charging)) {
      return StationState.charging;
    }
    return StationState.online;
  }

  int get chargingCount =>
      live.connectors.where((c) => c == ConnectorStatus.charging).length;

  AdminStation withLive(StationLive live) => AdminStation(
    id: id,
    number: number,
    name: name,
    address: address,
    maxPowerKw: maxPowerKw,
    pricePerKwh: pricePerKwh,
    partnerId: partnerId,
    live: live,
  );

  /// Case-insensitive substring of number, name or address; «ё» = «е».
  bool matches(String query) {
    final q = _fold(query.trim());
    if (q.isEmpty) return true;
    return [number, name, address ?? ''].any((f) => _fold(f).contains(q));
  }

  static String _fold(String s) => s.toLowerCase().replaceAll('ё', 'е');
}

/// One page of the list: `search` narrows everything, tab [counts] follow
/// it, `tab` (null — «Все») picks rows, [page] is clamped to what exists.
class StationsPage {
  factory StationsPage.of(
    List<AdminStation> all, {
    required String search,
    required StationState? tab,
    required int page,
  }) {
    final found = [
      for (final s in all)
        if (s.matches(search)) s,
    ];
    final counts = {
      for (final state in StationState.values)
        state: found.where((s) => s.state == state).length,
    };
    final rows = tab == null
        ? found
        : [
            for (final s in found)
              if (s.state == tab) s,
          ];
    final pageCount = rows.isEmpty ? 1 : (rows.length + perPage - 1) ~/ perPage;
    final current = page.clamp(0, pageCount - 1);
    return StationsPage._(
      rows: rows.skip(current * perPage).take(perPage).toList(),
      total: rows.length,
      found: found.length,
      counts: counts,
      page: current,
      pageCount: pageCount,
    );
  }

  const StationsPage._({
    required this.rows,
    required this.total,
    required this.found,
    required this.counts,
    required this.page,
    required this.pageCount,
  });

  static const perPage = 8;

  final List<AdminStation> rows;

  /// Rows on all pages of the current tab.
  final int total;

  /// Search matches across tabs («Все»).
  final int found;
  final Map<StationState, int> counts;
  final int page;
  final int pageCount;
}
