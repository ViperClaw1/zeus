/// Connector status as the CSMS reports it (`ConnectorStatus`).
enum ConnectorStatus {
  available,
  occupied,
  charging,
  faulted,
  unavailable,
  offline,
}

/// `ConnectorType` of the contract; [label] as on the plug.
enum ConnectorType {
  ccs2('CCS2'),
  type2('Type 2'),
  gbt('GB/T'),
  chademo('CHAdeMO');

  const ConnectorType(this.label);

  final String label;
}

/// A station's connector as the list and the quick view show it.
class AdminConnector {
  const AdminConnector({
    required this.id,
    required this.number,
    required this.type,
    required this.powerKw,
    required this.dc,
    required this.status,
  });

  final String id;

  /// `ocppConnectorId`; null — not reported.
  final int? number;
  final ConnectorType type;
  final int powerKw;

  /// Null — current type not reported.
  final bool? dc;
  final ConnectorStatus status;
}

/// Station status in the admin list and its tabs; disjoint.
enum StationState { online, charging, offline, error, disabled }

/// What a `station.status` event carries for an admin row.
class StationLive {
  const StationLive({
    required this.id,
    required this.online,
    required this.enabled,
    required this.availableConnectors,
    required this.totalConnectors,
    required this.connectors,
  });

  final String id;
  final bool online;

  /// The «Вкл» switch; false — no new charges, the client shows «Недоступна».
  final bool enabled;
  final int availableConnectors;
  final int totalConnectors;
  final List<AdminConnector> connectors;
}

/// A charge in progress (`activeSessions`), for the reset confirm.
class ActiveCharge {
  const ActiveCharge({required this.connector, required this.startedAt});

  /// `ocppConnectorId` of its connector; null — not reported.
  final int? connector;
  final DateTime startedAt;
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
    this.partnerName,
    this.partnerRateBp,
    this.barrierPhones,
    this.idleFeePerMinute = 0,
    this.ocppId = '',
    this.photos = const [],
    this.activeCharges = const [],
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

  /// Company name, else the partner's phone; null — a ZEUS station.
  final String? partnerName;

  /// Null — a ZEUS station.
  final int? partnerRateBp;

  /// Null — no barrier; empty — there is one, the number comes later.
  final List<String>? barrierPhones;

  /// Tiyn; 0 — none.
  final int idleFeePerMinute;

  /// `chargeBoxId` in the CSMS.
  final String ocppId;

  /// URLs, the oldest first.
  final List<String> photos;
  final StationLive live;

  /// As of the last `GET`: WS events don't carry them.
  final List<ActiveCharge> activeCharges;

  /// Entry by a call.
  bool get hasBarrier => barrierPhones != null;

  bool get idleFee => idleFeePerMinute > 0;

  /// Disabled wins (an admin's choice beats the link); then offline; then any
  /// faulted connector; then any charging one.
  StationState get state {
    if (!live.enabled) return StationState.disabled;
    if (!live.online) return StationState.offline;
    if (_has(ConnectorStatus.faulted)) return StationState.error;
    if (_has(ConnectorStatus.charging)) {
      return StationState.charging;
    }
    return StationState.online;
  }

  AdminConnector? connector(String id) =>
      live.connectors.where((c) => c.id == id).firstOrNull;

  bool _has(ConnectorStatus status) =>
      live.connectors.any((c) => c.status == status);

  int get chargingCount =>
      live.connectors.where((c) => c.status == ConnectorStatus.charging).length;

  AdminStation withLive(StationLive live) => AdminStation(
    id: id,
    number: number,
    name: name,
    address: address,
    maxPowerKw: maxPowerKw,
    pricePerKwh: pricePerKwh,
    partnerId: partnerId,
    partnerName: partnerName,
    partnerRateBp: partnerRateBp,
    barrierPhones: barrierPhones,
    idleFeePerMinute: idleFeePerMinute,
    ocppId: ocppId,
    photos: photos,
    live: live,
    activeCharges: activeCharges,
  );

  /// Case-insensitive substring of number, name or address; «ё» = «е».
  bool matches(String query) {
    final q = _fold(query.trim());
    if (q.isEmpty) return true;
    return [number, name, address ?? ''].any((f) => _fold(f).contains(q));
  }

  static String _fold(String s) => s.toLowerCase().replaceAll('ё', 'е');
}

/// Owner filter: null — all stations.
enum StationOwner { zeus, partners }

/// The filter panel (01.1), applied on the client. Empty sets don't narrow.
/// [types] and [powers] must meet on one connector: «CCS2 + 120 кВт» is a
/// 120 kW CCS2 plug, not a CCS2 and some other 120 kW one.
class StationFilter {
  const StationFilter({
    this.owner,
    this.partnerId,
    this.types = const {},
    this.powers = const {},
    this.barrier = false,
    this.idleFee = false,
    this.showDisabled = true,
  });

  final StationOwner? owner;

  /// One partner; only with [StationOwner.partners].
  final String? partnerId;
  final Set<ConnectorType> types;

  /// Connector power, kW.
  final Set<int> powers;

  /// Only stations with a barrier.
  final bool barrier;

  /// Only stations with an idle fee.
  final bool idleFee;

  /// On by default; off hides disabled stations from every tab.
  final bool showDisabled;

  /// Chosen chips and switches off their default («Фильтры · 4»); 0 — no
  /// filter.
  int get count =>
      (owner == null ? 0 : 1) +
      (partnerId == null ? 0 : 1) +
      types.length +
      powers.length +
      (barrier ? 1 : 0) +
      (idleFee ? 1 : 0) +
      (showDisabled ? 0 : 1);

  bool passes(AdminStation s) {
    if (owner == StationOwner.zeus && s.partnerId != null) return false;
    if (owner == StationOwner.partners && s.partnerId == null) return false;
    if (partnerId != null && s.partnerId != partnerId) return false;
    if (barrier && !s.hasBarrier) return false;
    if (idleFee && !s.idleFee) return false;
    if (!showDisabled && !s.live.enabled) return false;
    if (types.isEmpty && powers.isEmpty) return true;
    return s.live.connectors.any(
      (c) =>
          (types.isEmpty || types.contains(c.type)) &&
          (powers.isEmpty || powers.contains(c.powerKw)),
    );
  }

  /// Power chips: every connector power in the network, ascending.
  static List<int> powersOf(List<AdminStation> all) => {
    for (final s in all)
      for (final c in s.live.connectors) c.powerKw,
  }.toList()..sort();

  /// Partner picker: id → name and station count, by name.
  static List<({String id, String name, int stations})> partnersOf(
    List<AdminStation> all,
  ) {
    final byId = <String, ({String id, String name, int stations})>{};
    for (final s in all) {
      final id = s.partnerId;
      if (id == null) continue;
      final p = byId[id];
      byId[id] = (
        id: id,
        name: s.partnerName ?? '—',
        stations: (p?.stations ?? 0) + 1,
      );
    }
    return byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }
}

/// One page of the list: `search` and `filter` narrow everything, tab [counts] follow
/// it, `tab` (null — «Все») picks rows, [page] is clamped to what exists.
class StationsPage {
  factory StationsPage.of(
    List<AdminStation> all, {
    required String search,
    required StationState? tab,
    required int page,
    StationFilter filter = const StationFilter(),
  }) {
    final found = [
      for (final s in all)
        if (s.matches(search) && filter.passes(s)) s,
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
