// // // import 'package:flutter/material.dart';
// // // import 'package:geocoding/geocoding.dart';
// // // import 'package:geolocator/geolocator.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:vayu/config/constant.dart';
// // // import 'package:vayu/constants.dart';
// // // import 'package:vayu/models/favorite_locations.dart';
// // // import 'package:vayu/models/user.dart';
// // // import 'package:vayu/services/data_load.dart';
// // // import 'package:vayu/services/sensors_data.dart';
// // // import 'package:vayu/services/tokenStorage.dart';
// // // import 'package:vayu/utils/qualityDefine.dart';

// // // Future<User?> getUser() async {
// // //   User? user = await TokenStorage.getUser();

// // //   if (user == null) {
// // //     user = await DataLoad().fetchUser();
// // //   }

// // //   await getCurrentPosition();

// // //   return user;
// // // }

// // // String? currentLocationName;
// // // double? currentAqiValue;
// // // double? currentLat;
// // // double? currentLong;

// // // Future<void> getCurrentPosition() async {
// // //   try {
// // //     Position position = await Geolocator.getCurrentPosition(
// // //         desiredAccuracy: LocationAccuracy.high);
// // //     currentLat = position.latitude;
// // //     currentLong = position.longitude;

// // //     List<Placemark> placemarks =
// // //         await placemarkFromCoordinates(position.latitude, position.longitude);
// // //     Placemark place = placemarks[0];
// // //     currentLocationName = '${place.locality}';
// // //   } catch (e) {
// // //     print('Error getting current position: $e');
// // //   }
// // // }

// // // class DataShowing extends StatefulWidget {
// // //   const DataShowing({super.key});

// // //   @override
// // //   State<DataShowing> createState() => _DataShowingState();
// // // }

// // // class _DataShowingState extends State<DataShowing> {
// // //   double pmValue = 0.0;
// // //   double tempValue = 0.0;
// // //   double humidityValue = 0.0;
// // //   DateTime? lastUpdated;
// // //   String lastUpdate = 'No Info Available';
// // //   String? status;
// // //   final String msg = "Check Your Air Quality Today";

// // //   SensorDataFetcher _sensorDataFetcher = SensorDataFetcher();
// // //   late Future<User?> _futureUser;
// // //   List<FavoriteLocations> favoriteLocations = [];

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     fetchSensorData(-10, -10);
// // //     _futureUser = getUser();
// // //     getFavoriteLocations().then((value) {
// // //       setState(() {
// // //         favoriteLocations = value;
// // //       });
// // //     });
// // //   }
// // //   Future<Map<String, dynamic>> fetchSensorDataForLocation(
// // //       FavoriteLocations location) async {
// // //     return await _sensorDataFetcher.fetchDataValuesWithinRadius(
// // //         location.lat, location.lng);
// // //   }

// // //   Future<List<FavoriteLocations>> getFavoriteLocations() async {
// // //     return await TokenStorage.getFavoriteLocations();
// // //   }

// // //   Future<void> fetchSensorData(double latitude, double longitude) async {
// // //     try {
// // //       if (latitude == -10 && longitude == -10) {
// // //         Position position = await Geolocator.getCurrentPosition(
// // //             desiredAccuracy: LocationAccuracy.high);
// // //         latitude = position.latitude;
// // //         longitude = position.longitude;
// // //       }

// // //       // Make API call using SensorDataFetcher
// // //       Map<String, dynamic> sensorData = await _sensorDataFetcher
// // //           .fetchDataValuesWithinRadius(latitude, longitude);

// // //       setState(() {
// // //         pmValue = sensorData['pressure'] ?? 0.0;
// // //         tempValue = sensorData['temperature'] ?? 0.0;
// // //         humidityValue = sensorData['humidity'] ?? 0.0;
// // //         status = QualityDefine(pmValue).keys.first;

// // //         if (sensorData['timeLastUpdated'] != null) {
// // //           lastUpdated = DateTime.parse(sensorData['timeLastUpdated']);
// // //           lastUpdate = DateFormat('MMMM dd, yyyy').format(lastUpdated!);
// // //         }
// // //       });
// // //     } catch (e) {
// // //       print('Error fetching sensor data: $e');
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       body: FutureBuilder<User?>(
// // //         future: _futureUser,
// // //         builder: (ctx, snapshot) {
// // //           if (snapshot.connectionState == ConnectionState.waiting) {
// // //             return const Center(child: CircularProgressIndicator());
// // //           } else if (snapshot.hasError) {
// // //             return const Center(child: Text('An error occurred'));
// // //           } else if (snapshot.hasData) {
// // //             final user = snapshot.data!;
// // //             return SingleChildScrollView(
// // //               child: Column(
// // //                 children: <Widget>[
// // //                   Container(
// // //                     height: 220,
// // //                     width: double.infinity,
// // //                     decoration: BoxDecoration(
// // //                       gradient: LinearGradient(
// // //                         begin: Alignment.topLeft,
// // //                         end: Alignment.bottomRight,
// // //                         stops: const [0.0084, 0.9565],
// // //                         colors: [backgroundColor, backgroundColor],
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   Container(
// // //                     height: 140,
// // //                     width: MediaQuery.of(context).size.width / 1.2,
// // //                     decoration: BoxDecoration(
// // //                       color: backgroundColor,
// // //                       borderRadius: BorderRadius.circular(20),
// // //                       boxShadow: const [
// // //                         BoxShadow(
// // //                           color: Colors.grey,
// // //                           blurRadius: 10,
// // //                           offset: Offset(0, 5),
// // //                         )
// // //                       ],
// // //                     ),
// // //                     child: Align(
// // //                       alignment: Alignment.bottomCenter,
// // //                       child: Padding(
// // //                         padding: const EdgeInsets.only(bottom: 12),
// // //                         child: Text('Last Update at $lastUpdate',
// // //                             style:
// // //                                 Theme.of(context).primaryTextTheme.bodyMedium),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   const SizedBox(height: 25),
// // //                   Container(
// // //                     height: 310,
// // //                     width: MediaQuery.of(context).size.width / 1.1,
// // //                     decoration: BoxDecoration(
// // //                       color: Colors.white,
// // //                       borderRadius: BorderRadius.circular(20),
// // //                       boxShadow: const [
// // //                         BoxShadow(
// // //                           color: Colors.grey,
// // //                           blurRadius: 10,
// // //                           offset: Offset(0, 5),
// // //                         )
// // //                       ],
// // //                     ),
// // //                     child: Padding(
// // //                       padding: const EdgeInsets.all(12),
// // //                       child: Column(
// // //                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// // //                         children: [
// // //                           Row(
// // //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                             children: [
// // //                               Text('Favorite',
// // //                                   style: Theme.of(context)
// // //                                       .primaryTextTheme
// // //                                       .titleSmall),
// // //                               Container(
// // //                                 decoration: BoxDecoration(
// // //                                   color:
// // //                                       const Color.fromARGB(255, 223, 239, 223),
// // //                                   borderRadius: BorderRadius.circular(20),
// // //                                   border: Border.all(color: greenColor),
// // //                                 ),
// // //                                 child: const Row(
// // //                                   mainAxisAlignment:
// // //                                       MainAxisAlignment.spaceEvenly,
// // //                                   children: [
// // //                                     Text(
// // //                                       '  See All ',
// // //                                       style: TextStyle(
// // //                                           color: greenColor, fontSize: 15),
// // //                                     ),
// // //                                     Icon(Icons.arrow_right_alt_outlined,
// // //                                         color: greenColor, size: 22),
// // //                                   ],
// // //                                 ),
// // //                               )
// // //                             ],
// // //                           ),
// // //                           GridView.builder(
// // //                             shrinkWrap: true,
// // //                             physics: NeverScrollableScrollPhysics(),
// // //                             gridDelegate:
// // //                                 SliverGridDelegateWithFixedCrossAxisCount(
// // //                               crossAxisCount: 2,
// // //                               crossAxisSpacing: 10,
// // //                               mainAxisSpacing: 10,
// // //                             ),
// // //                             itemCount: favoriteLocations.length,
// // //                             itemBuilder: (context, index) {
// // //                               final location = favoriteLocations[index];
// // //                               return FutureBuilder(
// // //                                 future: fetchSensorDataForLocation(location),
// // //                                 builder: (ctx, snapshot) {
// // //                                   if (snapshot.connectionState ==
// // //                                       ConnectionState.waiting) {
// // //                                     return Center(
// // //                                       child: CircularProgressIndicator(),
// // //                                     );
// // //                                   } else if (snapshot.hasError) {
// // //                                     return Center(
// // //                                       child: Text('Error'),
// // //                                     );
// // //                                   } else if (snapshot.hasData) {
// // //                                     final sensorData = snapshot.data!;
// // //                                     return cardContainer(
// // //                                       location.locationName,
// // //                                       sensorData['pressure'],
// // //                                     );
// // //                                   } else {
// // //                                     return Center(child: Text('No data'));
// // //                                   }
// // //                                 },
// // //                               );
// // //                             },
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   SizedBox(height: 20),
// // //                 ],
// // //               ),
// // //             );
// // //           }
// // //           return const Center(child: Text('No data found'));
// // //         },
// // //       ),
// // //     );
// // //   }


// // //   Row iconVal({required IconData icon, required String value}) {
// // //     return Row(
// // //       mainAxisAlignment: MainAxisAlignment.start,
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Icon(
// // //           icon,
// // //           color: const Color.fromARGB(180, 0, 0, 0),
// // //           size: 19,
// // //         ),
// // //         Text(
// // //           ' $value',
// // //           style: const TextStyle(
// // //             fontSize: 14,
// // //             color: Color.fromARGB(180, 0, 0, 0),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Container cardContainer(String location, double aqi) {
// // //     final String status = QualityDefine(aqi).keys.first;
// // //     final Color color = QualityDefine(aqi).values.first;

// // //     return Container(
// // //       height: 110,
// // //       width: 160,
// // //       decoration: BoxDecoration(
// // //         color: color,
// // //         borderRadius: BorderRadius.circular(15),
// // //         boxShadow: const [
// // //           BoxShadow(
// // //             color: Colors.grey,
// // //             blurRadius: 10,
// // //             offset: Offset(0, 5),
// // //           )
// // //         ],
// // //       ),
// // //       child: Padding(
// // //         padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
// // //         child: Column(
// // //           crossAxisAlignment: CrossAxisAlignment.start,
// // //           children: [
// // //             Text(location, style: const TextStyle(fontSize: 12)),
// // //             Text(
// // //               status,
// // //               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// // //             ),
// // //             Text(
// // //               'AQI: ${aqi.toStringAsFixed(0)}',
// // //               style: const TextStyle(fontSize: 12),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }






// // class FavoritesMore extends StatelessWidget {
// //   const FavoritesMore({super.key, required this.favoriteLocations});

// //   final List<FavoriteLocations> favoriteLocations;

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //           title: Text('Favorites'),
// //           leading: IconButton(
// //             icon: const Icon(
// //               Icons.arrow_back,
// //               color: kPrimaryColor,
// //             ),
// //             onPressed: () {
// //               Navigator.pop(context);
// //             },
// //           )),
// //       body: Center(
// //         child: Container(
// //           decoration: BoxDecoration(
// //             color: Colors.white,
// //             borderRadius: BorderRadius.circular(20),
// //             boxShadow: const [
// //               BoxShadow(
// //                 color: Colors.grey,
// //                 blurRadius: 10,
// //                 offset: Offset(0, 5),
// //               ),
// //             ],
// //           ),
// //           child: Padding(
// //             padding: const EdgeInsets.all(12),
// //             child: favoriteLocations.isEmpty
// //                 ? Center(
// //                     child: Text(
// //                       'No favorite locations',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   )
// //                 : Column(
// //                     mainAxisAlignment: MainAxisAlignment.start,
// //                     children: [
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           Text('Favorite',
// //                               style: Theme.of(context)
// //                                   .primaryTextTheme
// //                                   .titleSmall),
// //                           Container(
// //                             decoration: BoxDecoration(
// //                               color: const Color.fromARGB(255, 223, 239, 223),
// //                               borderRadius: BorderRadius.circular(20),
// //                               border: Border.all(color: greenColor),
// //                             ),
// //                             child: GestureDetector(
// //                               onTap: () => Navigator.push(ctx,
// //                                   MaterialPageRoute(builder: (ctx) {
// //                                 return FavoritesMore();
// //                               })),
// //                               child: const Row(
// //                                 mainAxisAlignment:
// //                                     MainAxisAlignment.spaceEvenly,
// //                                 children: [
// //                                   Text(
// //                                     '  See All ',
// //                                     style: TextStyle(
// //                                         color: greenColor, fontSize: 15),
// //                                   ),
// //                                   Icon(Icons.arrow_right_alt_outlined,
// //                                       color: greenColor, size: 22),
// //                                 ],
// //                               ),
// //                             ),
// //                           )
// //                         ],
// //                       ),
// //                       const SizedBox(height: 10), // Adjust spacing as needed
// //                       Expanded(
// //                         child: GridView.builder(
// //                           shrinkWrap: true,
// //                           physics: NeverScrollableScrollPhysics(),
// //                           gridDelegate:
// //                               SliverGridDelegateWithFixedCrossAxisCount(
// //                             crossAxisCount: 2,
// //                             crossAxisSpacing: 10,
// //                             mainAxisSpacing: 10,
// //                           ),
// //                           itemCount: favoriteLocations.length > 4
// //                               ? 4
// //                               : favoriteLocations.length,
// //                           itemBuilder: (context, index) {
// //                             final location = favoriteLocations[index];
// //                             return FutureBuilder(
// //                               future: fetchSensorDataForLocation(location),
// //                               builder: (ctx, snapshot) {
// //                                 if (snapshot.connectionState ==
// //                                     ConnectionState.waiting) {
// //                                   return Center(
// //                                     child: CircularProgressIndicator(),
// //                                   );
// //                                 } else if (snapshot.hasError) {
// //                                   return Center(
// //                                     child: Text('Error'),
// //                                   );
// //                                 } else if (snapshot.hasData) {
// //                                   final sensorData = snapshot.data!;
// //                                   return cardContainer(
// //                                     location.locationName,
// //                                     sensorData['pressure'],
// //                                   );
// //                                 } else {
// //                                   return Center(child: Text('No data'));
// //                                 }
// //                               },
// //                             );
// //                           },
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Future<bool> deleteFavoriteLocation(FavoriteLocations fav) async {
// //     bool val = false;

// //     val = await TokenStorage.deleteFavoriteLocation(fav);
// //     favoriteLocations.removeWhere((element) =>
// //         element.locationName == fav.locationName &&
// //         element.lat == fav.lat &&
// //         element.lng == fav.lng);
// //     return val;
// //   }

// //   Future<Map<String, dynamic>> fetchSensorDataForLocation(
// //       FavoriteLocations location) async {
// //     return await SensorDataFetcher()
// //         .fetchDataValuesWithinRadius(location.lat, location.lng);
// //   }

// //   void _showDeleteConfirmationDialog(
// //       BuildContext context, FavoriteLocations fav) {
// //     showDialog(
// //       context: context,
// //       builder: (BuildContext context) {
// //         return AlertDialog(
// //           title: Text('Delete Confirmation'),
// //           content: Text(
// //               'Are you sure you want to delete  ${fav.locationName} from Favorite Locations?'),
// //           actions: <Widget>[
// //             TextButton(
// //               onPressed: () {
// //                 Navigator.of(context).pop(); // Dismiss the dialog
// //               },
// //               child: Text('No'),
// //             ),
// //             TextButton(
// //               onPressed: () {
// //                 deleteFavoriteLocation(fav).then((value) {
// //                   if (value) {
// //                     CustomToast.showSuccessMsg(
// //                         'Successfully deleted favorite location');
// //                     Navigator.of(context).pop(); // Dismiss the dialog
// //                   } else {
// //                     CustomToast.showErrorMsg(
// //                         'Failed to delete favorite location');
// //                   }
// //                 });

// //                 Navigator.of(context).pop(); // Dismiss the dialog
// //               },
// //               child: Text('Yes'),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }
// // }





// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:intl/intl.dart';
// import 'package:vayu/config/constant.dart';
// import 'package:vayu/constants.dart';
// import 'package:vayu/models/favorite_locations.dart';
// import 'package:vayu/models/user.dart';
// import 'package:vayu/screen/IOT_DATA/components/functions.dart';
// import 'package:vayu/screen/IOT_DATA/favorites_more.dart';
// import 'package:vayu/services/data_load.dart';
// import 'package:vayu/services/sensors_data.dart';
// import 'package:vayu/services/tokenStorage.dart';
// import 'package:vayu/utils/qualityDefine.dart';

// Future<User?> getUser() async {
//   User? user = await TokenStorage.getUser();

//   if (user == null) {
//     user = await DataLoad().fetchUser();
//   }

//   await getCurrentPosition();

//   return user;
// }

// String? currentLocationName;
// double? currentAqiValue;
// double? currentLat;
// double? currentLong;

// Future<void> getCurrentPosition() async {
//   try {
//     Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high);
//     currentLat = position.latitude;
//     currentLong = position.longitude;

//     List<Placemark> placemarks =
//         await placemarkFromCoordinates(position.latitude, position.longitude);
//     Placemark place = placemarks[0];
//     currentLocationName = '${place.locality}';
//   } catch (e) {
//     print('Error getting current position: $e');
//   }
// }

// Future<List<FavoriteLocations>> getFavoriteLocations() async {
//   List<FavoriteLocations> favoriteLocationsFromStorage =
//       await TokenStorage.getFavoriteLocations();

//   return favoriteLocationsFromStorage;
// }
// //fetch favorite Locations  from token storage and their aqi values from the api

// //fetch the current location of the user

// //get location name and aqi value

// //get the status of the aqi value

// class DataShowing extends StatefulWidget {
//   const DataShowing({super.key});

//   @override
//   State<DataShowing> createState() => _DataShowingState();
// }

// class _DataShowingState extends State<DataShowing> {
//   double pmValue = 0.0;

//   double tempValue = 0.0;

//   double humidityValue = 0.0;

//   DateTime? lastUpdated;

//   String lastUpdate = 'No Info Available';

//   String? status;
//   final String msg = "Check Your Air Quality Today";

//   SensorDataFetcher _sensorDataFetcher = SensorDataFetcher();
//   late Future<User?> _futureUser;

//   List<FavoriteLocations> favoriteLocations = [];

//   @override
//   void initState() {
//     super.initState();
//     fetchSensorData(-10, -10);
//     _futureUser = getUser();
//     getFavoriteLocations().then((value) {
//       favoriteLocations = value;
//     });
//   }

//   Future<void> fetchSensorData(double latitude, double longitude) async {
//     try {
//       if (latitude == -10 && longitude == -10) {
//         Position position = await Geolocator.getCurrentPosition(
//             desiredAccuracy: LocationAccuracy.high);
//         latitude = position.latitude;
//         longitude = position.longitude;
//       }

//       // Make API call using SensorDataFetcher
//       Map<String, dynamic> sensorData = await _sensorDataFetcher
//           .fetchDataValuesWithinRadius(latitude, longitude);

//       setState(() {
//         pmValue = sensorData['pressure'] ?? 0.0;
//         tempValue = sensorData['temperature'] ?? 0.0;
//         humidityValue = sensorData['humidity'] ?? 0.0;
//         status = QualityDefine(pmValue).keys.first;

//         if (sensorData['timeLastUpdated'] != null) {
//           lastUpdated = DateTime.parse(sensorData['timeLastUpdated']);
//           lastUpdate = DateFormat('MMMM dd, yyyy').format(lastUpdated!);
//         }
//       });
//     } catch (e) {
//       print('Error fetching sensor data: $e');
//       // Handle error as needed
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: FutureBuilder<User?>(
//           future: _futureUser,
//           builder: (ctx, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               return const Center(
//                 child: Text('An error occurred'),
//               );
//             } else if (snapshot.hasData) {
//               final user = snapshot.data!;
//               return SingleChildScrollView(
//                 child: Stack(
//                   children: <Widget>[
//                     Column(
//                       children: [
//                         Container(
//                           height: 220,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                               stops: const [0.0084, 0.9565],
//                               colors: [backgroundColor, backgroundColor],
//                             ),
//                           ),
//                         ),
//                         Container(
//                           height: 140,
//                           width: MediaQuery.of(context).size.width / 1.2,
//                           decoration: BoxDecoration(
//                             color: backgroundColor,
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: const [
//                               BoxShadow(
//                                 color: Colors.grey,
//                                 blurRadius: 10,
//                                 offset: Offset(0, 5),
//                               )
//                             ],
//                           ),
//                           child: Align(
//                             alignment: Alignment.bottomCenter,
//                             child: Padding(
//                               padding: const EdgeInsets.only(bottom: 12),
//                               child: Text('Last Update at $lastUpdate',
//                                   style: Theme.of(context)
//                                       .primaryTextTheme
//                                       .bodyMedium),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 25),
//                         Container(
//                           height: 390,
//                           width: MediaQuery.of(context).size.width / 1.1,
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: const [
//                               BoxShadow(
//                                 color: Colors.grey,
//                                 blurRadius: 10,
//                                 offset: Offset(0, 5),
//                               )
//                             ],
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(8),
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text('Favorite',
//                                         style: Theme.of(context)
//                                             .primaryTextTheme
//                                             .titleSmall),
//                                     Container(
//                                       decoration: BoxDecoration(
//                                         color: const Color.fromARGB(
//                                             255, 223, 239, 223),
//                                         borderRadius: BorderRadius.circular(20),
//                                         border: Border.all(color: greenColor),
//                                       ),
//                                       child: GestureDetector(
//                                         onTap: () => Navigator.pushNamed(
//                                             ctx, '/favorites_more'),
//                                         child: const Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceEvenly,
//                                           children: [
//                                             Text(
//                                               '  See All ',
//                                               style: TextStyle(
//                                                   color: greenColor,
//                                                   fontSize: 15),
//                                             ),
//                                             Icon(Icons.arrow_right_alt_outlined,
//                                                 color: greenColor, size: 22),
//                                           ],
//                                         ),
//                                       ),
//                                     )
//                                   ],
//                                 ),
//                                 GridView.builder(
//                                   shrinkWrap: true,
//                                   physics: NeverScrollableScrollPhysics(),
//                                   gridDelegate:
//                                       SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 2,
//                                     crossAxisSpacing: 10,
//                                     mainAxisSpacing: 10,
//                                   ),
//                                   itemCount: favoriteLocations.length > 4
//                                       ? 4
//                                       : favoriteLocations.length,
//                                   itemBuilder: (context, index) {
//                                     final location = favoriteLocations[index];
//                                     return FutureBuilder(
//                                       future: _sensorDataFetcher
//                                           .fetchDataValuesWithinRadius(
//                                               location.lat, location.lng),
//                                       builder: (ctx, snapshot) {
//                                         if (snapshot.connectionState ==
//                                             ConnectionState.waiting) {
//                                           return Center(
//                                             child: CircularProgressIndicator(),
//                                           );
//                                         } else if (snapshot.hasError) {
//                                           return Center(
//                                             child: Text('Error'),
//                                           );
//                                         } else if (snapshot.hasData) {
//                                           final sensorData = snapshot.data!;
//                                           return cardContainer(
//                                             location.locationName,
//                                             sensorData['pressure'],
//                                           );
//                                         } else {
//                                           return Center(child: Text('No data'));
//                                         }
//                                       },
//                                     );
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           height: 20,
//                         )
//                       ],
//                     ),
//                     Positioned(
//                       top: 40,
//                       left: 20,
//                       right: 20,
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Hi ${user.firstName} ${user.lastName} 👋',
//                                 style: Theme.of(context)
//                                     .primaryTextTheme
//                                     .titleMedium,
//                               ),
//                               const SizedBox(height: 5),
//                               Text(
//                                 msg,
//                                 style: Theme.of(context)
//                                     .primaryTextTheme
//                                     .bodyMedium,
//                               ),
//                             ],
//                           ),
//                           const CircleAvatar(
//                             radius: 22,
//                             backgroundImage:
//                                 AssetImage('assets/images/profile.jpg'),
//                           )
//                         ],
//                       ),
//                     ),
//                     Positioned(
//                       top: 130,
//                       left: 20,
//                       right: 20,
//                       child: Center(
//                         child: Column(
//                           children: [
//                             Container(
//                               height: 190,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[100],
//                                 borderRadius: BorderRadius.circular(20),
//                                 boxShadow: const [
//                                   BoxShadow(
//                                     color: Colors.grey,
//                                     blurRadius: 10,
//                                     offset: Offset(0, 5),
//                                   )
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.only(
//                                   top: 20,
//                                   left: 16,
//                                   bottom: 10,
//                                 ),
//                                 child: Column(
//                                   children: [
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Column(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.start,
//                                           children: [
//                                             Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment
//                                                       .spaceBetween,
//                                               children: [
//                                                 const Icon(
//                                                   Icons.location_on_outlined,
//                                                   color: Colors.grey,
//                                                 ),
//                                                 Text(
//                                                   currentLocationName ??
//                                                       'Your Location',
//                                                   overflow:
//                                                       TextOverflow.ellipsis,
//                                                   style: const TextStyle(
//                                                       fontSize: 14,
//                                                       color: Colors.grey),
//                                                 ),
//                                               ],
//                                             ),
//                                             Text(
//                                               status ?? 'Undefined',
//                                               style: const TextStyle(
//                                                 fontSize: 18,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Row(
//                                           children: [
//                                             progressCircle(pmValue),
//                                             const SizedBox(width: 15),
//                                             progressCircle(pmValue),
//                                           ],
//                                         ),
//                                         IconButton(
//                                           icon: const Icon(
//                                             size: 18,
//                                             Icons.info_outlined,
//                                             color: Colors.grey,
//                                           ),
//                                           onPressed: () {},
//                                         )
//                                       ],
//                                     ),
//                                     const SizedBox(height: 10),
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         const Text(
//                                           'Click the bell icon to get notification',
//                                           style: TextStyle(
//                                               fontSize: 12,
//                                               overflow: TextOverflow.ellipsis),
//                                         ),
//                                         IconButton(
//                                           icon: const Icon(
//                                             Icons.notification_add_outlined,
//                                             color: Colors.red,
//                                           ),
//                                           onPressed: () {},
//                                         )
//                                       ],
//                                     ),
//                                     const Padding(
//                                       padding:
//                                           EdgeInsets.only(left: 0, right: 0),
//                                       child: Divider(
//                                         color: Colors.grey,
//                                         thickness: 1,
//                                       ),
//                                     ),
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceAround,
//                                       children: [
//                                         iconVal(
//                                             icon: Icons.thermostat_outlined,
//                                             value:
//                                                 '${tempValue.toStringAsFixed(1)}°C'),
//                                         iconVal(
//                                             icon: Icons.water_drop_outlined,
//                                             value:
//                                                 '${humidityValue.toStringAsFixed(1)}%'),
//                                         iconVal(
//                                             icon: Icons.wb_sunny_outlined,
//                                             value: temperature(tempValue))
//                                       ],
//                                     )
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//             return const Center(child: Text('No data found'));
//           }),
//     );
//   }

//   Future<Map<String, dynamic>> fetchSensorDataForLocation(
//       FavoriteLocations location) async {
//     return await _sensorDataFetcher.fetchDataValuesWithinRadius(
//         location.lat, location.lng);
//   }
// }
