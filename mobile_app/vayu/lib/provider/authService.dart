import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:vayu/constants.dart';
import 'package:vayu/utils/customToast.dart';

import '../models/user.dart';

class AuthService {
  final String _baseUrl = ApiConstants.baseUrl;

  Future<bool> login(String username, String password) async {
    var response = await http.post(
      Uri.parse('$_baseUrl/login'),
      body: {'username': username, 'password': password},
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      // Replace this with your actual authentication logic
      return data['success'];
    } else {
      throw Exception('Failed to login');
    }
  }

  Future<bool> signup(User user) async {
    print(User.toJson(user));

    try {
      print('before response');
      print('$_baseUrl/users/signup');
      var response = await http.post(
        Uri.parse('$_baseUrl/users/signup'),
        body: User.toJson(user),
      );
      print('after response');
      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);

        CustomToast.showSuccessMsg('Signup successful');
        // Replace this with your actual signup logic
        return true;
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'];
        CustomToast.showErrorMsg(errorMessage);
        throw Exception(
            'Failed to signup. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');

      return false;
    }
  }
}
