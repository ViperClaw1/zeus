import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';

/// Role of the signed-in employee (admin or accountant); `null` → login
/// screen (router redirect). Set in `main()` after restoring the session from
/// the refresh cookie.
final sessionProvider = StateProvider<Role?>((ref) => null);
