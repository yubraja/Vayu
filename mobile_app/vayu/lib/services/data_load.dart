
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:vayu/constants.dart';
import 'package:vayu/models/user.dart';

class DataLoad{
    final String _baseUrl = ApiConstants.baseUrl;




  Future<User> fetchUser() async {
    final response = await http.get(Uri.parse(_baseUrl+'/users/me'));

    if (response.statusCode == 200) {
      // If the server returns an OK response, then parse the JSON.
      return User.fromJson(jsonDecode(response.body));
    } else {
      // If the server returns an error response, then throw an exception.
      throw Exception('Failed to load album');
    }
  }


}