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

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final json = jsonEncode(user);
    await _storage.write(key: 'user', value: json);
  }

  static Future<User?> getUser() async {
    final json = await _storage.read(key: 'user');
    if (json == null) {
      return null;
    }

    final userMap = jsonDecode(json);
    return User.fromJson(userMap);
  }
}
