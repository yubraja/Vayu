import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vayu/models/routes.dart';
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

  static Future<void> saveRouteID(String routeID, double initialLat,
      double initialLng, double finishLat, double finishLng) async {



    Routes route = Routes(
      routeID: routeID,
      initialLat: initialLat,
      initialLng: initialLng,
      finishLat: finishLat,
      finishLng: finishLng,
    );

    final json = jsonEncode(route.toJson());
    
    await _storage.write(key: 'route', value: json);
  }

  static Future<Routes?> getRouteID() async {

    final jsonString = await _storage.read(key: 'route');
    if (jsonString == null) {
      return null;
    }

    final routeMap = jsonDecode(jsonString);
    return Routes.fromJson(routeMap);

  }


  static Future<void> clearRouteID() async {
    await _storage.delete(key: 'route');
  }


  static Future<void> saveDeviceId(String deviceId) async {
    await _storage.write(key:'device_id', value: deviceId);
  }

 static Future<void> clearSavedDeviceId() async {
    await _storage.delete(key:'device_id');
  }

  static Future<String?> getDeviceId() async {
    return await _storage.read(key:'device_id');
  }
}
