import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:vayu/core/network/http_client.dart';
import 'package:vayu/core/config/api_config.dart';
import 'package:vayu/core/models/user.dart';
import 'package:vayu/core/storage/secure_storage.dart';
import 'package:vayu/shared/widgets/app_toast.dart';

class DataLoad {
  final String baseUrl = ApiConfig.baseUrl;

  HttpInterceptor _httpInterceptor = HttpInterceptor();

  Future<User> fetchUser(context) async {
    try {
      final response = await _httpInterceptor.get('/users/me');

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        // If the server returns an OK response, then parse the JSON.
        final user = User.fromJson(jsonDecode(response.body));

        TokenStorage.saveUser(user);

        return user;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');

        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
        throw Exception('Unauthorized: Token Invalid');
      } else {
        print('Failed to fetch user: ${response.statusCode}');
        throw Exception('Failed to load User from server');
      }
    } catch (e) {
      print('Error fetching user: $e');
      throw e; // Rethrow the exception to propagate it further
    }
  }
}
