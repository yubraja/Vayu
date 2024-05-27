import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:vayu/constants.dart';
import 'package:vayu/utils/customToast.dart';

import '../models/user.dart';

class AuthService {
  final String _baseUrl = ApiConstants.baseUrl;

  Future<bool> login(String email, String password) async {
    try {
      var response = await http.post(Uri.parse('$_baseUrl/auth/login'),
          body: jsonEncode({'email': email, 'password': password}));

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);

        print(data);
        // Replace this with your actual authentication logic

        CustomToast.showSuccessMsg('Login successful');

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

  //requestpin

  Future<bool> requestOTP(String email) async {
    try {
      var response = await http.post(Uri.parse('$_baseUrl/auth/request-otp'),
          body: jsonEncode({'email': email}));

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        return true;
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'];
        CustomToast.showErrorMsg(errorMessage);

        throw Exception(
            'Failed to request pin. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');

      return false;
    }
  }

  Future<bool> verifyPin(String otp, String email) async {
    try {
      var response = await http.post(Uri.parse('$_baseUrl/auth/verify-otp'),
          body: jsonEncode({'email': email, 'otpCode': otp}));

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);

        print(data);
        // Replace this with your actual verification logic

        CustomToast.showSuccessMsg('Pin verification successful');

        return true;
      } else {
        var data = jsonDecode(response.body);
        print(data);
        var errorMessage = data['message'];
        CustomToast.showErrorMsg(errorMessage);
        throw Exception(
            'Failed to verify pin. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');

      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    try {
      var response = await http.post(
          Uri.parse('$_baseUrl/auth/forgot-password'),
          body: jsonEncode({'email': email}));

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        CustomToast.showSuccessMsg('Pin successfully sent');
        return true;
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'];
        CustomToast.showErrorMsg(errorMessage);

        throw Exception(
            'Failed to send code . Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');

      return false;
    }
  }

  Future<bool> resetPassword(String password, String otp) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/auth/reset-password'),
        body: jsonEncode({'token': otp, 'password': password}),
      );
      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        CustomToast.showSuccessMsg('Password reset successful');
        return true;
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'];
        CustomToast.showErrorMsg(errorMessage);
        throw Exception(
            'Failed to reset password. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
      return false;
    }
  }
}
