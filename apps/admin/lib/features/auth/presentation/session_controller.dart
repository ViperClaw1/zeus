import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signed in as admin: `false` → login screen (router redirect). Set in
/// `main()` after restoring the session from the refresh cookie.
final sessionProvider = StateProvider<bool>((ref) => false);
