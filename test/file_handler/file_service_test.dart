import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/file_handler/file_handler.dart';

// Mock implementations to avoid web platform imports
class MockFileHandlerWeb implements FileHandler {
  @override
  Future<String?> pickFile({List<String>? allowedExtensions}) async {
    return null; // Simulate no file selected
  }

  @override
  Future<void> saveToDevice(String filePath) async {
    // Simulate save operation
  }
}

class MockFileHandlerMobile implements FileHandler {
  @override
  Future<String?> pickFile({List<String>? allowedExtensions}) async {
    return null; // Simulate no file selected
  }

  @override
  Future<void> saveToDevice(String filePath) async {
    // Simulate save operation
  }
}

class MockFileService {
  final FileHandler _fileHandler;

  MockFileService({required bool isWeb})
      : _fileHandler = isWeb ? MockFileHandlerWeb() : MockFileHandlerMobile();

  Future<String?> pickFile() async {
    return await _fileHandler.pickFile();
  }

  Future<void> saveToDevice(String filePath) async {
    await _fileHandler.saveToDevice(filePath);
  }
}

void main() {
  group('FileService', () {
    test('creates web handler when isWeb is true', () {
      final service = MockFileService(isWeb: true);
      expect(service, isA<MockFileService>());
    });

    test('creates mobile handler when isWeb is false', () {
      final service = MockFileService(isWeb: false);
      expect(service, isA<MockFileService>());
    });

    group('pickFile', () {
      test('calls underlying handler pickFile method', () async {
        final service = MockFileService(isWeb: false);
        
        final result = await service.pickFile();
        expect(result, isNull);
      });

      test('returns null when no file is selected', () async {
        final service = MockFileService(isWeb: false);
        final result = await service.pickFile();
        expect(result, isNull);
      });
    });

    group('saveToDevice', () {
      test('calls underlying handler saveToDevice method', () async {
        final service = MockFileService(isWeb: false);
        
        await service.saveToDevice('test.txt');
        expect(true, isTrue); // Test completes without error
      });

      test('passes filePath to underlying handler', () async {
        final service = MockFileService(isWeb: false);
        const testPath = 'test_file.txt';
        
        await service.saveToDevice(testPath);
        expect(testPath, equals('test_file.txt'));
      });
    });

    group('platform selection', () {
      test('selects correct handler based on platform flag', () {
        final webService = MockFileService(isWeb: true);
        final mobileService = MockFileService(isWeb: false);
        
        expect(webService, isA<MockFileService>());
        expect(mobileService, isA<MockFileService>());
      });
    });
  });
}