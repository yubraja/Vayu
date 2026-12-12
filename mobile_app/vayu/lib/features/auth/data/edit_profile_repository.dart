import 'dart:convert';

import 'package:vayu/core/network/http_client.dart';
import 'package:vayu/core/config/api_config.dart';
import 'package:vayu/core/models/user.dart';
import 'package:vayu/core/storage/secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:vayu/shared/widgets/app_toast.dart';

class EditVal {
  final String _baseUrl = ApiConfig.baseUrl;
    final HttpInterceptor _httpInterceptor = HttpInterceptor();

  Future<bool> updateUser(
      String firstName, String lastName, String email) async {
    try {
      // print('Remotely fetching user from server');
      // String? token = await TokenStorage.getAccessToken();
      // print('Token: $token');

      // if (token == null) {
      //   throw Exception('No token found');
      // }


      final response = await _httpInterceptor.put(
        '/users/me',
        {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
        },
      );

      // final response = await http.put(
      //   Uri.parse(_baseUrl + '/users/me'),
      //   headers: {
      //     'Content-Type': 'application/json',
      //     'Authorization': 'Bearer $token',
      //   },
      //   body: jsonEncode({
      //     'firstName': firstName,
      //     'lastName': lastName,
      //     'email': email,
      //   }),
      // );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        // If the server returns an OK response, then parse the JSON.
        final user = User.fromJson(jsonDecode(response.body));

        TokenStorage.saveUser(user);

        return true;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
        throw Exception('Unauthorized: Token Invalid');
      } else {
        print('Failed to Edit user: ${response.statusCode}');
        throw Exception('Failed to load User from server');
      }
    } catch (e) {
      print('Error Editing  user: $e');
      throw e; // Rethrow the exception to propagate it further
    }
  }

  Future<bool> changePassword(String oldPassword, String newPassword, String confirmPassword) async {
    try {
      String? token = await TokenStorage.getAccessToken();
      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/users/change-password'), // Correct the URL if needed
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'confirmedNewPassword': confirmPassword,
        }),
      );

      print('Request URL: ${response.request?.url}');
      print('Request Headers: ${response.request?.headers}');
      print('Request Body: ${response.body}');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode.toString().startsWith('2')) {
        return true;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
        throw Exception('Unauthorized: Token Invalid');
      } else {
        print('Failed to Change Password: ${response.statusCode}');
        throw Exception('Failed to Change Password');
      }
    } catch (e) {
      print('Error Changing Password: $e');
      CustomToast.showErrorMsg('Error Changing Password');
      return false;
    }
  }
}


