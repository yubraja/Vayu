import 'package:flutter/material.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/data_load.dart';
import 'package:vayu/services/tokenStorage.dart';

class UserProvider with ChangeNotifier {
  User? _user;
  final DataLoad _dataLoad = DataLoad();

  User? get user => _user;

  Future<void> fetchUser() async {
    _user = await TokenStorage.getUser();
    if (_user == null) {
      try {
        _user = await _dataLoad.fetchUser();
        _user != null ? await TokenStorage.saveUser(_user!) : null;
      } catch (e) {
        // Handle error fetching user data from API
        print('Error fetching user data: $e');
      }
    }
    notifyListeners();
  }

  Future<void> clearUser() async {
    await TokenStorage.clearUser();
    _user = null;
    notifyListeners();
  }
}
