import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_core/zeus_core.dart';

/// [maxMb] is checked before the file is read into memory.
Future<PickedFile?> pickFile({
  required String accept,
  required int maxMb,
}) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept;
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
  if (file.size > maxMb * 1024 * 1024) throw const PayloadTooLargeFailure();
  final bytes = (await file.arrayBuffer().toDart).toDart.asUint8List();
  return (name: file.name, bytes: bytes);
}
