import 'file_handler.dart';
import 'platforms/file_handler_mobile.dart';

class FileService {
  final FileHandler _fileHandler;

  // Constructor selects the correct platform-specific handler.
  FileService()
      : _fileHandler = FileHandlerMobile();

  // Pick a file
  Future<String?> pickFile() async {
    return await _fileHandler.pickFile();
  }

  // Save a file to the user's device
  Future<void> saveToDevice(String filePath) async {
    await _fileHandler.saveToDevice(filePath);
  }
}
