/// Saves a downloaded file in the browser; the VM (tests) has no downloads.
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/file_saver_stub.dart'
    if (dart.library.js_interop) 'package:zeus_admin/app/file_saver_web.dart';

/// `(name, bytes, mime)`; overridden in tests.
typedef FileSaver = void Function(String name, Uint8List bytes, String mime);

final fileSaverProvider = Provider<FileSaver>((ref) => saveFile);
