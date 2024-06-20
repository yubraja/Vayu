import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:vayu/constants.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';

class DataLoad {
  final String _baseUrl = ApiConstants.baseUrl;

  Future<User> fetchUser() async {
    try {
      print('Remotely fetching user from server');
      String? token = await TokenStorage.getAccessToken();
      print('Token: $token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse(_baseUrl + '/users/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        // If the server returns an OK response, then parse the JSON.
        final user = User.fromJson(jsonDecode(response.body));
        return user;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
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
