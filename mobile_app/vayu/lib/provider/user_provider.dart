import 'package:flutter/material.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/data_load.dart';
import 'package:vayu/services/tokenStorage.dart';

class UserProvider with ChangeNotifier {
  User? _user;

  User? get user {
    // If user is already loaded, return it.
    if (_user != null) {
      return _user;
    }

    // If user is not loaded, fetch it.
    fetchUser();
    return null; // While fetching, return null.
  }

  Future<void> fetchUser() async {
    // Try to get user from TokenStorage
    User? storedUser = await TokenStorage.getUser();

    // If user is found in TokenStorage, use it
    if (storedUser != null) {
      _user = storedUser;
      print(_user);
      notifyListeners();
      return;
    }

    // If user is not found in TokenStorage, fetch from API
    try {
      final DataLoad _dataLoad = DataLoad();

      User fetchedUser = await _dataLoad.fetchUser();
      if (fetchedUser != null) {
        print('api');
        print(user);
        _user = fetchedUser;
        await TokenStorage.saveUser(fetchedUser);
        notifyListeners();
      }
    } catch (e) {
      // Handle error fetching user data from API
      print('Error fetching user data: $e');
    }
  }

  Future<void> clearUser() async {
    await TokenStorage.clearTokens();
    _user = null;
    notifyListeners();
  }
}
