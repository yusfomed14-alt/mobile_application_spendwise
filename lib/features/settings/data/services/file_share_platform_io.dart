import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes [bytes] to a temporary file and opens the native share sheet.
Future<String> shareFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  required String subject,
  Rect? sharePositionOrigin,
}) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, fileName));
  await file.writeAsBytes(bytes, flush: true);

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      subject: subject,
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
  return file.path;
}

/// Saves [bytes] directly to local PC/device storage (Downloads or Documents)
/// and returns the resulting file path.
Future<String> saveFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  String? directoryPathOverride,
}) async {
  final Directory targetDir;
  if (directoryPathOverride != null) {
    targetDir = Directory(directoryPathOverride);
  } else {
    targetDir =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
  }
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }

  final file = await _resolveUniqueFile(targetDir, fileName);
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<File> _resolveUniqueFile(Directory directory, String fileName) async {
  final baseName = p.basenameWithoutExtension(fileName);
  final extension = p.extension(fileName);
  var candidate = File(p.join(directory.path, fileName));
  var counter = 1;
  while (await candidate.exists()) {
    candidate = File(p.join(directory.path, '$baseName ($counter)$extension'));
    counter++;
  }
  return candidate;
}
