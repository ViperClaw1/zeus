import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Runs [refresh] holding the `zeus.refresh` Web Lock: browser tabs share
/// one refresh cookie, and two parallel refreshes of one token revoke the
/// whole chain. The second tab waits, then refreshes with the rotated cookie.
Future<bool> withRefreshLock(Future<bool> Function() refresh) async {
  var ok = false;
  JSPromise<JSAny?> granted(web.Lock? _) =>
      refresh().then((value) => ok = value).toJS;
  await web.window.navigator.locks.request('zeus.refresh', granted.toJS).toDart;
  return ok;
}
