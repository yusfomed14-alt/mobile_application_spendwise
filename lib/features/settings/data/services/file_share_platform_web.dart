import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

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
