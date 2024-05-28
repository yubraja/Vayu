import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/services/data_save.dart';

import 'package:geocoding/geocoding.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng _initialLocation = LatLng(27.7172, 85.3240);

  MapController _mapController = MapController();
  bool _locationPermissionGranted = false;
  List<LatLng> _routeLocations = [];
  List<PollutionData>? _pollutionData = [];
  Timer? _timer;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkGps();
    _getCurrentLocation();
    _fetchPollutionData();
    _startPeriodicLocationUpdates();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _searchLocation(String query) async {
    try {
      List<Location> locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        Location location = locations.first;
        LatLng latLng = LatLng(location.latitude, location.longitude);
        _mapController.move(latLng, 18);
      }
    } catch (e) {
      print('Error searching location: $e');
    }
  }

  Future<void> _checkGps() async {
    if (!(await Geolocator.isLocationServiceEnabled())) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Can't get current location"),
            content:
                const Text('Please make sure you enable GPS and try again'),
            actions: <Widget>[
              TextButton(
                child: const Text('Ok'),
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return Future.error('Location services are disabled.');
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return Future.error('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return Future.error(
            'Location permissions are permanently denied, we cannot request permissions.');
      }

      Position position = await Geolocator.getCurrentPosition();

      setState(() {
        _initialLocation = LatLng(position.latitude, position.longitude);
        _locationPermissionGranted = true;
      });

      // Save current location data
      DataSave dataSave = DataSave();
      await dataSave.saveData(position.latitude, position.longitude);

      // Fetch route data to update the map
      _fetchRouteData();

      // Move the map to the new location
      _mapController.move(_initialLocation, _mapController.zoom);
    } catch (e) {
      print("Error getting current location: $e");
    }
  }

  Future<void> _fetchRouteData() async {
    DataSave dataSave = DataSave();
    List<LatLng> locations = await dataSave.getSavedLocations();
    print(locations);
    setState(() {
      _routeLocations = locations;
    });
  }

  Future<void> _fetchPollutionData() async {
    DataSave dataSave = DataSave();
    List<PollutionData> pollutionData =
        (await dataSave.getPollutionData())?.cast<PollutionData>() ?? [];
    setState(() {
      _pollutionData = pollutionData;
    });
  }

  void _startPeriodicLocationUpdates() {
    _timer = Timer.periodic(Duration(seconds: 30), (timer) async {
      await _getCurrentLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: _getCurrentLocation,
          backgroundColor: Colors.white,
          child: Icon(
            Icons.location_on,
            color: kPrimaryColor,
          ),
        ),
        body: Stack(
          children: [
            FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialZoom: 18,
                  initialCenter: _initialLocation,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.vayu',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _initialLocation,
                        child: Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 50.0,
                        ),
                      )
                    ],
                  ),
                  CircleLayer(circles: _buildPollutionCircles()),
                ]),
            Positioned(
              top: 30,
              left: 5,
              right: 5,
              child: Container(
                child: SearchBar(
                  controller: _searchController,
                  padding: WidgetStateProperty.all(
                      EdgeInsets.only(left: 20, right: 10)),
                  leading: Icon(Icons.search),
                  backgroundColor: WidgetStateProperty.all(Colors.white),
                  hintText: 'Search for a location',
                  onSubmitted: (value) => _searchLocation(value),
                ),
              ),
            ),
          ],
        ));
  }

  List<CircleMarker> _buildPollutionCircles() {
    if (_pollutionData == null) return [];

    return _pollutionData!.map((data) {
      return CircleMarker(
        point: data.location,
        color: _getColorForPollutionIndex(data.value).withOpacity(0.5),
        radius: 10.0,
        useRadiusInMeter: true,
      );
    }).toList();
  }

  Color _getColorForPollutionIndex(double index) {
    // Define your color logic based on the pollution index
    // For example, you can use a gradient or predefined color ranges
    // Here's a simple example:
    if (index < 50) {
      return Colors.green; // Good
    } else if (index < 100) {
      return Colors.yellow; // Moderate
    } else if (index < 150) {
      return Colors.orange; // Unhealthy for Sensitive Groups
    } else if (index < 200) {
      return Colors.red; // Unhealthy
    } else if (index < 300) {
      return Colors.purple; // Very Unhealthy
    } else {
      return Colors.deepPurple; // Hazardous
    }
  }
}
