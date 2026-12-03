import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../storage/safe_secure_storage.dart';
import '../models/user_model.dart';

class UserCacheStorage {
  UserCacheStorage({FlutterSecureStorage? storage})
      : _storage = SafeSecureStorage(storage ?? appSecureStorage);
  static final UserCacheStorage instance = UserCacheStorage();

  final SafeSecureStorage _storage;
  static const _userKey = 'cached_user_info';

  Future<void> saveUser(UserModel user) async {
    final map = {
      'id': user.id,
      'email': user.email,
      if (user.fullName != null) 'fullName': user.fullName,
      if (user.avatarUrl != null) 'avatarUrl': user.avatarUrl,
    };
    await _storage.write(_userKey, jsonEncode(map));
  }

  Future<UserModel?> getUser() async {
    final jsonStr = await _storage.read(_userKey);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return UserModel(
        id: map['id'] is int ? map['id'] as int : int.tryParse(map['id'].toString()) ?? 0,
        email: map['email']?.toString() ?? '',
        fullName: map['fullName']?.toString(),
        avatarUrl: map['avatarUrl']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    await _storage.delete(_userKey);
  }
}
