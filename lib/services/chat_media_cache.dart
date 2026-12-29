import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ChatMediaCache {
  ChatMediaCache._();

  static Future<String?> persistForOutbox({
    required String sourcePath,
    required String localId,
  }) async {
    if (sourcePath.isEmpty) return null;
    final source = File(sourcePath);
    if (!await source.exists()) return sourcePath;
    try {
      final base = await getApplicationDocumentsDirectory();
      final dir = Directory('${base.path}/chat_outbox');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final ext = p.extension(sourcePath);
      final destPath = '${dir.path}/$localId${ext.isNotEmpty ? ext : '.bin'}';
      await source.copy(destPath);
      return destPath;
    } catch (_) {
      return sourcePath;
    }
  }
}
