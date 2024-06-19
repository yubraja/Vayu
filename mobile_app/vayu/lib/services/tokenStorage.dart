import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vayu/models/user.dart';

class TokenStorage {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> saveAccessToken(String token) async {
    await _storage.write(key: 'access_token', value: token);
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  static Future<void> clearTokens() async {
    await _storage.deleteAll();
  }

  static Future<void> saveUser(User user) async {
    final json = jsonEncode(user.toJson());
    await _storage.write(key: 'user', value: json);
  }

  static Future<User?> getUser() async {
    final jsonString = await _storage.read(key: 'user');
    if (jsonString == null) {
      return null;
    }

    final userMap = jsonDecode(jsonString);
    return User.fromJson(userMap);
  }

  static Future<void> clearUser() async {
    await _storage.delete(key: 'user');
  }
}
