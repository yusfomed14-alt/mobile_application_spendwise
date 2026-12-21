import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

/// Shares or downloads [csv] in web browsers (Chrome / Edge).
Future<String> shareCsvFile({
  required String csv,
  required String fileName,
  Rect? sharePositionOrigin,
}) async {
  final bytes = Uint8List.fromList(utf8.encode(csv));
  final xFile = XFile.fromData(bytes, mimeType: 'text/csv', name: fileName);

  await SharePlus.instance.share(
    ShareParams(
      files: [xFile],
      fileNameOverrides: [fileName],
      subject: 'SpendWise Expenses Export',
      sharePositionOrigin: sharePositionOrigin,
      downloadFallbackEnabled: true,
    ),
  );
  return fileName;
}
