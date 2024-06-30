import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vayu/auth/Screens/Login/login_screen.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:vayu/main.dart'; // Import the file where navigatorKey is defined


class HttpInterceptor {
  final String _baseUrl = ApiConstants.baseUrl;

  Future<http.Response> get(String endpoint) async {
    try {
      String? token = await TokenStorage.getAccessToken();

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse(_baseUrl + endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
          navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
        );
        throw Exception('Unauthorized: Token Invalid');
      }

      return response;
    } catch (e) {
      print('Error making GET request: $e');
      throw e;
    }
  }

  Future<http.Response> post(
      String endpoint, Map<String, dynamic> body) async {
    try {
      String? token = await TokenStorage.getAccessToken();

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse(_baseUrl + endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
         navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
        );
        throw Exception('Unauthorized: Token Invalid');
      }

      return response;
    } catch (e) {
      print('Error making POST request: $e');
      throw e;
    }
  }

  // Add other HTTP methods (put, delete, etc.) similarly if needed



  //for put method

  Future<http.Response> put(
      String endpoint, Map<String, dynamic> body) async {
    try {
      String? token = await TokenStorage.getAccessToken();

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse(_baseUrl + endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
          navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
        );
        throw Exception('Unauthorized: Token Invalid');
      }

      return response;
    } catch (e) {
      print('Error making PUT request: $e');
      throw e;
    }
  }
}
