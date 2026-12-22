import 'package:flutter_test/flutter_test.dart';
import 'package:wordsky_community_edition/core/storage/local_storage_service.dart';

class FakeLocalStorageService implements LocalStorageService {
  final Map<String, dynamic> _data = {};

  @override
  Future<bool> setString(String key, String value) async {
    _data[key] = value;
    return true;
  }

  @override
  String? getString(String key) => _data[key] as String?;

  @override
  Future<bool> setBool(String key, bool value) async {
    _data[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _data[key] as bool?;

  @override
  Future<bool> setInt(String key, int value) async {
    _data[key] = value;
    return true;
  }

  @override
  int? getInt(String key) => _data[key] as int?;

  @override
  Future<bool> remove(String key) async {
    _data.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    _data.clear();
    return true;
  }
}

void main() {
  group('LocalStorageService Tests', () {
    test('Stores and retrieves values correctly', () async {
      final storage = FakeLocalStorageService();
      await storage.setString('test_key', 'test_value');
      expect(storage.getString('test_key'), equals('test_value'));

      await storage.setBool('bool_key', true);
      expect(storage.getBool('bool_key'), isTrue);

      await storage.remove('test_key');
      expect(storage.getString('test_key'), isNull);
    });
  });
}
