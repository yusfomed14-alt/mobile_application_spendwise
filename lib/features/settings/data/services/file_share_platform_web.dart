import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';
import 'package:web/web.dart' as web;

/// Shares or downloads [bytes] in web browsers (Chrome / Edge).
Future<String> shareFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  required String subject,
  Rect? sharePositionOrigin,
}) async {
  final xFile = XFile.fromData(bytes, mimeType: mimeType, name: fileName);

  await SharePlus.instance.share(
    ShareParams(
      files: [xFile],
      fileNameOverrides: [fileName],
      subject: subject,
      sharePositionOrigin: sharePositionOrigin,
      downloadFallbackEnabled: true,
    ),
  );
  return fileName;
}

/// Saves [bytes] directly to PC storage by triggering a browser download.
Future<String> saveFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  String? directoryPathOverride,
}) async {
  final blob = web.Blob(
    <JSUint8Array>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final objectUrl = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = objectUrl
    ..download = fileName
    ..style.display = 'none';

  final container = web.document.body;
  if (container != null) {
    container.appendChild(anchor);
    anchor.click();
    anchor.remove();
  } else {
    anchor.click();
  }

  // Defer revoking so the browser can finish reading the Blob before cleanup.
  unawaited(
    Future<void>.delayed(
      const Duration(seconds: 10),
      () => web.URL.revokeObjectURL(objectUrl),
    ),
  );
  return fileName;
}
