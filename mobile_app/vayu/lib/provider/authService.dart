import 'package:http/http.dart' as http;
import 'package:vayu/config/apiResponse.dart';
import 'dart:convert';

import 'package:vayu/constants.dart';
import 'package:vayu/models/signup_user.dart';
import 'package:vayu/models/token.dart';
import 'package:vayu/provider/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';

import '../models/user.dart';

class AuthService {
  final String _baseUrl = ApiConstants.baseUrl;
  Future<APIResponse<User>> login(String email, String password) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        body: jsonEncode({'email': email, 'password': password}),
        headers: {'Content-Type': 'application/json'},
      );
      print(response.statusCode);
      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);

        // Assuming the JWT is in `data['jwt']`
        String jwtToken = data['jwt'];
        User user = User.fromJson(data['user']);

        print(user);

        await TokenStorage.saveAccessToken(jwtToken);
        await TokenStorage.saveUser(data['user']);
        return APIResponse(success: true, data: user);
      } else {
        var data = jsonDecode(response.body);
        print(data);
        var errorMessage = data['message'] ?? 'Unknown error';
        CustomToast.showErrorMsg(errorMessage);
        return APIResponse(
          success: false,
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('Error: $e');
      return APIResponse(success: false, message: e.toString());
    }
  }


  Future<APIResponse<dynamic>> signup(SignUpUser user) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/users/signup'),
        body: jsonEncode(SignUpUser.toJson(user)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        return APIResponse(success: true, data: data);
      } else {
        var data = jsonDecode(response.body);
        print(data);
        var errorMessage = _extractErrorMessage(data['message']);
        CustomToast.showErrorMsg(errorMessage);
        return APIResponse(
            success: false,
            message: errorMessage,
            statusCode: response.statusCode);
      }
    } catch (e) {
      print('Error: $e');
      return APIResponse(success: false, message: e.toString());
    }
  }

  String _extractErrorMessage(dynamic message) {
    if (message is String) {
      return message;
    } else if (message is List<dynamic> && message.isNotEmpty) {
      return message.first.toString(); // Extract the first item from the list
    } else {
      return 'Unknown error';
    }
  }

  Future<APIResponse<bool>> requestOTP(String email) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/auth/request-otp'),
        body: jsonEncode({'email': email}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        return APIResponse(success: true, data: true);
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'] ?? 'Unknown error';
        CustomToast.showErrorMsg(errorMessage);
        return APIResponse(
            success: false,
            message: errorMessage,
            statusCode: response.statusCode);
      }
    } catch (e) {
      print('Error: $e');
      return APIResponse(success: false, message: e.toString());
    }
  }

  Future<APIResponse<bool>> verifyPin(String otp, String email) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/auth/verify-otp'),
        body: jsonEncode({'email': email, 'otpCode': otp}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        return APIResponse(success: true, data: true);
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'] ?? 'Unknown error';
        CustomToast.showErrorMsg(errorMessage);
        return APIResponse(
            success: false,
            message: errorMessage,
            statusCode: response.statusCode);
      }
    } catch (e) {
      print('Error: $e');
      return APIResponse(success: false, message: e.toString());
    }
  }

  Future<APIResponse<bool>> forgotPassword(String email) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/auth/forgot-password'),
        body: jsonEncode({'email': email}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        CustomToast.showSuccessMsg('Pin successfully sent');
        return APIResponse(success: true, data: true);
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'] ?? 'Unknown error';
        CustomToast.showErrorMsg(errorMessage);
        return APIResponse(
          success: false,
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('Error: $e');
      return APIResponse(success: false, message: e.toString());
    }
  }

  Future<APIResponse<bool>> resetPassword(String password, String otp) async {
    try {
      var response = await http.post(
        Uri.parse('$_baseUrl/auth/reset-password'),
        body: jsonEncode({'token': otp, 'password': password}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        print(data);
        CustomToast.showSuccessMsg('Password reset successful');
        return APIResponse(success: true, data: true);
      } else {
        var data = jsonDecode(response.body);
        var errorMessage = data['message'] ?? 'Unknown error';
        CustomToast.showErrorMsg(errorMessage);
        return APIResponse(
            success: false,
            message: errorMessage,
            statusCode: response.statusCode);
      }
    } catch (e) {
      print('Error: $e');
      return APIResponse(success: false, message: e.toString());
    }
  }
}
