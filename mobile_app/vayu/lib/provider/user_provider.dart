// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:vayu/models/user.dart';
// import 'package:vayu/services/data_load.dart';
// import 'package:vayu/services/tokenStorage.dart';

// class UserProvider with ChangeNotifier {
//   User? user;
//   String? currentLocationName;
//   double? currentLat;
//   double? currentLong;

//   UserProvider() {
//     loadUserData();
//   }

//   Future<void> loadUserData() async {
//     user = await TokenStorage.getUser();
//     if (user == null) {
//       user = await DataLoad().fetchUser();
//     }
//     await getCurrentPosition();
//     notifyListeners();
//   }

//   Future<void> getCurrentPosition() async {
//     Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high);
//     currentLat = position.latitude;
//     currentLong = position.longitude;

//     List<Placemark> placemarks =
//         await placemarkFromCoordinates(position.latitude, position.longitude);
//     Placemark place = placemarks[0];
//     currentLocationName = place.name;
//     notifyListeners();
//   }
// }
