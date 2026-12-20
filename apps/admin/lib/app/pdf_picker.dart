/// The browser's file dialog; the VM (tests) has none.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/pdf_picker_stub.dart'
    if (dart.library.js_interop) 'package:zeus_admin/app/pdf_picker_web.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';

/// Null — nothing chosen. Over 10 MB → `PayloadTooLargeFailure`.
final pdfPickerProvider = Provider<Future<PickedFile?> Function()>(
  (ref) => pickPdf,
);
