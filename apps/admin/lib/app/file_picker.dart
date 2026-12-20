/// The browser's file dialog; the VM (tests) has none.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/file_picker_stub.dart'
    if (dart.library.js_interop) 'package:zeus_admin/app/file_picker_web.dart';
import 'package:zeus_admin/app/picked_file.dart';

/// Null — nothing chosen. Over the server's limit → `PayloadTooLargeFailure`.
final pdfPickerProvider = Provider<Future<PickedFile?> Function()>(
  (ref) =>
      () => pickFile(accept: 'application/pdf,.pdf', maxMb: 10),
);

final photoPickerProvider = Provider<Future<PickedFile?> Function()>(
  (ref) =>
      () => pickFile(accept: 'image/jpeg,image/png,image/webp', maxMb: 5),
);
