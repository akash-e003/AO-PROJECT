import 'dart:io';
import 'package:path_provider/path_provider.dart';

enum FileCategory {
  documents,
  images,
  videos,
  audio,
  archives,
  apk,
  all
}

class FileUtils {
  static const List<String> _docExts = ['.pdf', '.docx', '.xlsx', '.pptx', '.txt', '.doc'];
  static const List<String> _imgExts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.heic'];
  static const List<String> _vidExts = ['.mp4', '.mov', '.mkv', '.avi'];
  static const List<String> _audExts = ['.mp3', '.wav', '.aac', '.m4a'];
  static const List<String> _arcExts = ['.zip', '.rar', '.7z'];
  static const List<String> _apkExts = ['.apk'];

  static Future<List<File>> getFiles(FileCategory category) async {
    List<File> files = [];
    try {
      Directory? rootDir;
      if (Platform.isAndroid) {
        rootDir = Directory('/storage/emulated/0');
      } else {
        rootDir = await getApplicationDocumentsDirectory();
      }

      if (rootDir.existsSync()) {
        List<String> extensionsToMatch = _getExtensions(category);
        await _scanDirectory(rootDir, files, extensionsToMatch, category);
      }
    } catch (e) {
      print("Error scanning files: $e");
    }
    
    // Sort by modified date descending
    files.sort((a, b) {
      try {
        return b.lastModifiedSync().compareTo(a.lastModifiedSync());
      } catch (e) {
        return 0;
      }
    });

    return files.take(100).toList(); // Limit to 100 for performance in this demo
  }

  static List<String> _getExtensions(FileCategory category) {
    switch (category) {
      case FileCategory.documents: return _docExts;
      case FileCategory.images: return _imgExts;
      case FileCategory.videos: return _vidExts;
      case FileCategory.audio: return _audExts;
      case FileCategory.archives: return _arcExts;
      case FileCategory.apk: return _apkExts;
      case FileCategory.all: return [];
    }
  }

  static Future<void> _scanDirectory(Directory dir, List<File> files, List<String> exts, FileCategory cat, [int depth = 0]) async {
    if (depth > 4) return; // Prevent scanning too deep

    try {
      var entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          if (cat == FileCategory.all) {
            files.add(entity);
          } else {
            String path = entity.path.toLowerCase();
            if (exts.any((ext) => path.endsWith(ext))) {
              files.add(entity);
            }
          }
        } else if (entity is Directory) {
          // Skip hidden directories (like .android, .git)
          if (!entity.path.split('/').last.startsWith('.')) {
            await _scanDirectory(entity, files, exts, cat, depth + 1);
          }
        }
      }
    } catch (e) {
      // Ignore permission denied errors on specific system folders
    }
  }

  static String formatBytes(int bytes, int decimals) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = (bytes.toString().length - 1) ~/ 3;
    var value = bytes / (1024 * i).clamp(1, double.infinity);
    if (i == 0) return "$bytes B";
    return "${value.toStringAsFixed(decimals)} ${suffixes[i]}";
  }

  static FileCategory getFileCategory(String path) {
    String p = path.toLowerCase();
    if (_docExts.any((e) => p.endsWith(e))) return FileCategory.documents;
    if (_imgExts.any((e) => p.endsWith(e))) return FileCategory.images;
    if (_vidExts.any((e) => p.endsWith(e))) return FileCategory.videos;
    if (_audExts.any((e) => p.endsWith(e))) return FileCategory.audio;
    if (_arcExts.any((e) => p.endsWith(e))) return FileCategory.archives;
    if (_apkExts.any((e) => p.endsWith(e))) return FileCategory.apk;
    return FileCategory.all;
  }
}
