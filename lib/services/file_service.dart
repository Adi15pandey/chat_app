import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class FileService {
  Future<String?> saveImage(File imageFile) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(path.join(directory.path, 'chat_images'));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = await imageFile.copy(
        path.join(imagesDir.path, fileName),
      );
      return savedFile.path;
    } catch (e) {
      return null;
    }
  }

  Future<String?> saveVideo(File videoFile) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final videosDir = Directory(path.join(directory.path, 'chat_videos'));
      if (!await videosDir.exists()) {
        await videosDir.create(recursive: true);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';
      final savedFile = await videoFile.copy(
        path.join(videosDir.path, fileName),
      );
      return savedFile.path;
    } catch (e) {
      return null;
    }
  }

  Future<String?> saveFile(File file, String fileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filesDir = Directory(path.join(directory.path, 'chat_files'));
      if (!await filesDir.exists()) {
        await filesDir.create(recursive: true);
      }

      final savedFile = await file.copy(
        path.join(filesDir.path, fileName),
      );
      return savedFile.path;
    } catch (e) {
      return null;
    }
  }

  String getFileName(String filePath) {
    return path.basename(filePath);
  }

  String getFileExtension(String filePath) {
    return path.extension(filePath).toLowerCase();
  }
}
