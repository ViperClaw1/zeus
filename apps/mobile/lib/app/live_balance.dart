import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/charging/presentation/active_session.dart';
import 'package:zeus_mobile/features/charging/presentation/session_controller.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';

/// The balance every screen shows, tiyn: the wallet minus the cost of the
/// session in progress — `GET /wallet` does not subtract it until the
/// settlement (spec charging-session). Follows the session over its own
/// socket. `null` until the wallet is known: never a made-up zero.
final AutoDisposeProvider<int?> liveBalanceProvider =
    Provider.autoDispose<int?>((ref) {
      final wallet = ref.watch(balanceProvider);
      final active = ref.watch(activeSessionProvider).valueOrNull;
      final balance = wallet.valueOrNull;
      if (active == null) return balance;

      ref.listen(
        sessionProvider(active.id).select((s) => s.valueOrNull?.status),
        (_, _) => ref
          ..invalidate(balanceProvider)
          ..invalidate(activeSessionProvider),
      );
      final session =
          ref.watch(sessionProvider(active.id)).valueOrNull ?? active;
      if (balance == null) return null;
      // Just ended: the old wallet stays on screen until the settled one is
      // read, so its cost still counts — the amount must not jump up and back.
      final owes = session.active || wallet.isLoading;
      return owes ? max(0, balance - session.cost) : balance;
    });
