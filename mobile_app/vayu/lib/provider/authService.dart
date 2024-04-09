import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:vayu/constants.dart';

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

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        // Replace this with your actual signup logic
        print(data);
        return true;
      } else {
        throw Exception(
            'Failed to signup. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
      throw Exception('Error: $e');
    }
  }
}




// class AuthModel extends ChangeNotifier {
//   AuthService _authService = AuthService();
//   bool _loggedIn = false;

//   bool get loggedIn => _loggedIn;

//   Future login(String username, String password) async {
//     _loggedIn = await _authService.login(username, password);
//     notifyListeners();
//   }

//   Future signup(String username, String password) async {
//     _loggedIn = await _authService.signup(username, password);
//     notifyListeners();
//   }
// }

// void main() {
//   runApp(
//     ChangeNotifierProvider(
//       create: (context) => AuthModel(),
//       child: MyApp(),
//     ),
//   );
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Consumer<AuthModel>(
//         builder: (context, auth, child) {
//           if (auth.loggedIn) {
//             return HomePage();
//           } else {
//             return LoginPage();
//           }
//         },
//       ),
//     );
//   }
// }

// class HomePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Text('Home Page'),
//       ),
//     );
//   }
// }

// class LoginPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: RaisedButton(
//           onPressed: () {
//             Provider.of<AuthModel>(context, listen: false)
//                 .login('test', 'password');
//           },
//           child: Text('Login'),
//         ),
//       ),
//     );
//   }
// }
