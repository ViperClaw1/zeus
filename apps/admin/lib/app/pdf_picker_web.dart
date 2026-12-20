import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_core/zeus_core.dart';

/// The server's limit; checked before the file is read into memory.
const int _maxBytes = 10 * 1024 * 1024;

Future<PickedFile?> pickPdf() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'application/pdf,.pdf';
  final closed = Completer<void>();
  void close(web.Event _) {
    if (!closed.isCompleted) closed.complete();
  }

  input
    ..addEventListener('change', close.toJS)
    ..addEventListener('cancel', close.toJS)
    ..click();
  await closed.future;
  final file = input.files?.item(0);
  if (file == null) return null;
  if (file.size > _maxBytes) throw const PayloadTooLargeFailure();
  final bytes = (await file.arrayBuffer().toDart).toDart.asUint8List();
  return (name: file.name, bytes: bytes);
}
