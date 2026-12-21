import 'dart:io';
import 'dart:ui';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes [csv] to a temporary file and opens the native share sheet.
Future<String> shareCsvFile({
  required String csv,
  required String fileName,
  Rect? sharePositionOrigin,
}) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, fileName));
  await file.writeAsString(csv);

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv')],
      subject: 'SpendWise Expenses Export',
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
  return file.path;
}
