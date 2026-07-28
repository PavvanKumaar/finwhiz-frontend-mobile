import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:finwhiz/core/auth/user_cache_storage.dart';
import 'package:finwhiz/core/models/user_model.dart';

void main() {
  group('UserCacheStorage Tests', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('getUser returns null when nothing is saved', () async {
      final storage = UserCacheStorage();
      final user = await storage.getUser();
      expect(user, isNull);
    });

    test('saveUser and getUser round-trips user fields', () async {
      final storage = UserCacheStorage();
      final user = UserModel(
        id: 101,
        email: 'alice@example.com',
        fullName: 'Alice Smith',
        avatarUrl: 'https://example.com/avatar.png',
      );

      await storage.saveUser(user);
      final retrieved = await storage.getUser();

      expect(retrieved, isNotNull);
      expect(retrieved!.id, 101);
      expect(retrieved.email, 'alice@example.com');
      expect(retrieved.fullName, 'Alice Smith');
      expect(retrieved.avatarUrl, 'https://example.com/avatar.png');
    });

    test('clear deletes saved user', () async {
      final storage = UserCacheStorage();
      final user = UserModel(id: 1, email: 'test@example.com');

      await storage.saveUser(user);
      expect(await storage.getUser(), isNotNull);

      await storage.clear();
      expect(await storage.getUser(), isNull);
    });
  });
}
