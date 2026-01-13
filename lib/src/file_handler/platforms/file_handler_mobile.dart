import 'dart:io';
import 'package:core_shared/src/file_handler/file_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class FileHandlerMobile implements FileHandler {
  @override
  Future<String?> pickFile({List<String>? allowedExtensions}) async {
    final result = await FilePicker.platform.pickFiles(
      allowedExtensions: allowedExtensions,
      type: allowedExtensions != null ? FileType.custom : FileType.any,
    );
    if (result == null) {
      return null;
    }
    return result.files.single.path; // Returns the file path
  }

  @override
  Future<void> saveToDevice(String filePath) async {
    final file = File(filePath);
    final dir = await getApplicationDocumentsDirectory();
    await file.copy('${dir.path}/$filePath');
    print("File saved to ${dir.path}/$filePath");
  }
}
