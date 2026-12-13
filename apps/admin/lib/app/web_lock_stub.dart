/// One isolate, one interceptor: nothing to coordinate outside a browser.
Future<bool> withRefreshLock(Future<bool> Function() refresh) => refresh();
