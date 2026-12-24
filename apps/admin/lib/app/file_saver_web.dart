import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// A blob link clicked once: the browser saves it under [name].
void saveFile(String name, Uint8List bytes, String mime) {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: mime),
  );
  final url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..click();
  web.URL.revokeObjectURL(url);
}
