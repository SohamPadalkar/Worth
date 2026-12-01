import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class FileExportService {
  FileExportService._();

  static Future<ShareResult> shareBackup(String content) {
    return _shareFile(
      content: content,
      prefix: 'worth_backup',
      extension: 'json',
      mimeType: 'application/json',
    );
  }

  static Future<ShareResult> shareCsv(String content) {
    return _shareFile(
      content: content,
      prefix: 'worth_transactions',
      extension: 'csv',
      mimeType: 'text/csv',
    );
  }

  static Future<ShareResult> _shareFile({
    required String content,
    required String prefix,
    required String extension,
    required String mimeType,
  }) async {
    final temporaryDirectory = await getTemporaryDirectory();

    final timestamp = DateFormat('yyyyMMdd_HHmmss_SSS').format(DateTime.now());

    final filename = '${prefix}_$timestamp.$extension';

    final file = File('${temporaryDirectory.path}/$filename');

    await file.writeAsString(content, flush: true);

    return SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: filename,
      ),
    );
  }

  static Future<String?> pickBackup() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result.isEmpty) return null;

    final selected = result.first;
    final path = selected.path;

    if (path == null) {
      throw const FormatException('Could not access the selected file.');
    }

    final file = File(path);

    const maximumSize = 50 * 1024 * 1024;

    if (await file.length() > maximumSize) {
      throw const FormatException('Backup file exceeds the 50 MB limit.');
    }

    return file.readAsString();
  }
}
