import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_sheet.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/stations_map.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Client home (Figma «Главная», 137:16596): the 2GIS map with the logo,
/// balance, «Сканировать QR» and profile over it. Lives in `app/` because it
/// combines the stations and wallet features. [mapBuilder] is replaced in
/// widget tests: the SDK needs native code.
class ClientHomeScreen extends ConsumerWidget {
  const ClientHomeScreen({this.mapBuilder = StationsMap.new, super.key});

  final Widget Function({
    required List<Station> stations,
    required ValueChanged<Station> onStationTap,
    Key? key,
  })
  mapBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stations = ref.watch(stationsProvider);
    // A wallet error hides the pill: the map stays usable.
    final balance = ref.watch(balanceProvider).valueOrNull;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: switch (stations) {
              AsyncData(:final value) => mapBuilder(
                stations: value,
                onStationTap: (s) => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => StationSheet(station: s),
                ),
              ),
              AsyncError(:final error) => ErrorView(
                message: error is AppFailure
                    ? error.message(l10n)
                    : l10n.errorUnknown,
                retryLabel: l10n.retry,
                onRetry: () => ref.invalidate(stationsProvider),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(
                        width: 72,
                        child: FittedBox(child: ZeusLogo()),
                      ),
                      if (balance != null)
                        ZeusBalancePill(
                          amount: formatTenge(balance),
                          actionLabel: l10n.topUp,
                          onAction: () => context.push('/client/topup'),
                        ),
                    ],
                  ),
                  const Spacer(),
                  _BottomBar(l10n: l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ZeusButton(
          label: l10n.scanQr,
          trailing: const ZeusIcon(
            ZeusIcons.scan,
            color: ZeusColors.brandCyan,
          ),
          // QR scanner — Н5 (charging-session.md).
          onPressed: () => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
        ),
      ),
      const SizedBox(width: 16),
      ZeusRoundButton(
        icon: ZeusIcons.user,
        semanticLabel: l10n.profile,
        onPressed: () => context.push('/client/profile'),
      ),
    ],
  );
}
