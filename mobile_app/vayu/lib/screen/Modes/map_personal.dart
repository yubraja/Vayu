// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:vayu/constants.dart';
// import 'package:vayu/services/data_save.dart';

// import 'package:geocoding/geocoding.dart';
// import 'package:vayu/utils/customToast.dart';

// class MapPersonal extends StatefulWidget {
//   const MapPersonal({Key? key}) : super(key: key);

//   @override
//   _MapPersonalState createState() => _MapPersonalState();
// }

// class _MapPersonalState extends State<MapPersonal> {
//   LatLng _initialLocation = LatLng(27.7172, 85.3240);

//   MapController _mapController = MapController();
//   bool _locationPermissionGranted = false;
//   List<LatLng> _routeLocations = [];
//   List<PollutionData>? _pollutionData = [];
//   Timer? _timer;
//   TextEditingController _searchController = TextEditingController();
//   LatLng? _searchLocationVal;
//   String _currentLocationName = '';

//   List<LatLng> _favoriteLocations = [];
//   bool _isSearchActive = false;

//   @override
//   void initState() {
//     super.initState();
//     _checkGps();
//     _getCurrentLocation();
//     _fetchPollutionData();
//     _startPeriodicLocationUpdates();
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   Future<void> _checkGps() async {
//     if (!(await Geolocator.isLocationServiceEnabled())) {
//       showDialog(
//         context: context,
//         builder: (BuildContext context) {
//           return AlertDialog(
//             title: const Text("Can't get current location"),
//             content:
//                 const Text('Please make sure you enable GPS and try again'),
//             actions: <Widget>[
//               TextButton(
//                 child: const Text('Ok'),
//                 onPressed: () {
//                   Navigator.of(context, rootNavigator: true).pop();
//                 },
//               ),
//             ],
//           );
//         },
//       );
//     }
//   }

//   Future<void> _getCurrentLocation() async {
//     try {
//       bool serviceEnabled;
//       LocationPermission permission;

//       serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         return Future.error('Location services are disabled.');
//       }

//       permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           return Future.error('Location permissions are denied');
//         }
//       }

//       if (permission == LocationPermission.deniedForever) {
//         return Future.error(
//             'Location permissions are permanently denied, we cannot request permissions.');
//       }

//       Position position = await Geolocator.getCurrentPosition();

//       // Save current location data
//       DataSave dataSave = DataSave();
//       await dataSave.saveData(position.latitude, position.longitude);

//       _fetchRouteData();
//     } catch (e) {
//       print("Error getting current location: $e");
//       CustomToast.showErrorMsg(
//           'Error getting current location. Please try again.');
//     }
//   }

//   Future<void> _fetchRouteData() async {
//     DataSave dataSave = DataSave();
//     List<LatLng> locations = await dataSave.getSavedLocations();
//     print(locations);
//     setState(() {
//       _routeLocations = locations;
//     });
//   }

//   Future<void> _fetchPollutionData() async {
//     DataSave dataSave = DataSave();
//     List<PollutionData> pollutionData =
//         (await dataSave.getPollutionData())?.cast<PollutionData>() ?? [];
//     setState(() {
//       _pollutionData = pollutionData;
//     });
//   }

//   void _startPeriodicLocationUpdates() {
//     _timer = Timer.periodic(Duration(seconds: 30), (timer) async {
//       await _getCurrentLocation();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         body: Stack(
//           children: [
//             FlutterMap(
//               mapController: _mapController,
//               options: MapOptions(
//                 initialCenter: _initialLocation,
//                 initialZoom: 18,
//               ),
//               children: [
//                 TileLayer(
//                   urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                   userAgentPackageName: 'com.example.vayu',
//                 ),
//                 MarkerLayer(
//                   markers: [
//                     Marker(
//                       width: 80.0,
//                       height: 80.0,
//                       point: _initialLocation,
//                       child: Icon(
//                         Icons.location_on,
//                         color: kPrimaryColor,
//                         size: 50.0,
//                       ),
//                     ),
//                     if (_searchLocationVal != null)
//                       Marker(
//                         width: 80.0,
//                         height: 80.0,
//                         point: _searchLocationVal!,
//                         child: Icon(
//                           Icons.location_on,
//                           color: Colors.red,
//                           size: 50.0,
//                         ),
//                       ),
//                     ..._favoriteLocations
//                         .map((loc) => Marker(
//                               width: 80.0,
//                               height: 80.0,
//                               point: loc,
//                               child: Icon(
//                                 Icons.favorite,
//                                 color: Colors.red,
//                                 size: 50.0,
//                               ),
//                             ))
//                         .toList(),
//                   ],
//                 ),
//                 CircleLayer(circles: _buildPollutionCircles()),
//                 MarkerLayer(markers: _buildPollutionMarkers()),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   List<CircleMarker> _buildPollutionCircles() {
//     if (_pollutionData == null) return [];

//     return _pollutionData!.map((data) {
//       return CircleMarker(
//         point: data.location,
//         color: _getColorForPollutionIndex(data.value).withOpacity(0.5),
//         radius: 40.0,
//         useRadiusInMeter: true,
//       );
//     }).toList();
//   }

//   List<Marker> _buildPollutionMarkers() {
//     if (_pollutionData == null) return [];

//     return _pollutionData!.map((data) {
//       return Marker(
//         width: 80.0,
//         height: 80.0,
//         point: data.location,
//         child: Center(
//           child: Text(
//             data.value.toStringAsFixed(2),
//             style: TextStyle(
//               fontSize: 8,
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       );
//     }).toList();
//   }

//   Color _getColorForPollutionIndex(double index) {
//     if (index < 50) {
//       return Colors.green; // Good
//     } else if (index < 100) {
//       return Colors.yellow; // Moderate
//     } else if (index < 150) {
//       return Colors.orange; // Unhealthy for Sensitive Groups
//     } else if (index < 200) {
//       return Colors.red; // Unhealthy
//     } else if (index < 300) {
//       return Colors.purple; // Very Unhealthy
//     } else {
//       return Colors.deepPurple; // Hazardous
//     }
//   }
// }
