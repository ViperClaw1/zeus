import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a file to the system sheet: open, save or send. [origin] is where
/// the sheet points on an iPad (it fails there without one).
typedef FileSharer =
    Future<void> Function(
      Uint8List bytes, {
      required String name,
      required String mimeType,
      required Rect? origin,
    });

/// The API gives files only with a token, so a link can't open them: the app
/// downloads and shares. Replaced in tests: the sheet is native.
final fileSharerProvider = Provider<FileSharer>(
  (ref) => (bytes, {required name, required mimeType, required origin}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType)],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      ),
    );
  },
);
