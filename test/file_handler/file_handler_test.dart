import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/file_handler/file_handler.dart';

class TestFileHandler implements FileHandler {
  String? mockResult;
  Exception? mockException;
  List<String>? lastAllowedExtensions;
  String? lastFilePath;

  @override
  Future<String?> pickFile({List<String>? allowedExtensions}) async {
    lastAllowedExtensions = allowedExtensions;
    if (mockException != null) throw mockException!;
    return mockResult;
  }

  @override
  Future<void> saveToDevice(String filePath) async {
    lastFilePath = filePath;
    if (mockException != null) throw mockException!;
  }
}

void main() {
  group('FileHandler', () {
    late TestFileHandler handler;

    setUp(() {
      handler = TestFileHandler();
    });

    test('can be implemented', () {
      expect(handler, isA<FileHandler>());
    });

    group('pickFile', () {
      test('returns string when file is picked', () async {
        handler.mockResult = '/path/to/file.txt';
        
        final result = await handler.pickFile();
        
        expect(result, equals('/path/to/file.txt'));
      });

      test('returns null when no file is picked', () async {
        handler.mockResult = null;
        
        final result = await handler.pickFile();
        
        expect(result, isNull);
      });

      test('passes allowedExtensions parameter', () async {
        final extensions = ['pdf', 'jpg'];
        
        await handler.pickFile(allowedExtensions: extensions);
        
        expect(handler.lastAllowedExtensions, equals(extensions));
      });

      test('handles null allowedExtensions', () async {
        await handler.pickFile(allowedExtensions: null);
        
        expect(handler.lastAllowedExtensions, isNull);
      });

      test('throws exception when error occurs', () async {
        handler.mockException = Exception('Pick failed');
        
        expect(
          () => handler.pickFile(),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('saveToDevice', () {
      test('saves file with given path', () async {
        const filePath = '/path/to/save/file.txt';
        
        await handler.saveToDevice(filePath);
        
        expect(handler.lastFilePath, equals(filePath));
      });

      test('throws exception when error occurs', () async {
        handler.mockException = Exception('Save failed');
        
        expect(
          () => handler.saveToDevice('test.txt'),
          throwsA(isA<Exception>()),
        );
      });

      test('handles empty file path', () async {
        await handler.saveToDevice('');
        
        expect(handler.lastFilePath, equals(''));
      });
    });
  });
}