/// Cross-tab lock around the cookie refresh (ADR-0015): the browser build
/// uses Web Locks, the VM (tests) runs the refresh directly.
library;

export 'web_lock_stub.dart' if (dart.library.js_interop) 'web_lock_web.dart';
