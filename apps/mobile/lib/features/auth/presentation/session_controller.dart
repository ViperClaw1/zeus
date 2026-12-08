import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';

/// Role read from secure storage before `runApp` (see `bootstrap()`).
final initialRoleProvider = Provider<Role?>((ref) => null);

/// Who is signed in: `null` → login screen. Drives the router redirect
/// (ADR-0003: role picks ClientShell or PartnerShell).
final sessionProvider = StateProvider<Role?>(
  (ref) => ref.read(initialRoleProvider),
);
