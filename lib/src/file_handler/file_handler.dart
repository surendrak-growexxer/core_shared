// lib/src/file_handler.dart

abstract class FileHandler {
  Future<String?> pickFile({List<String>? allowedExtensions});
  Future<void> saveToDevice(String filePath);
}
