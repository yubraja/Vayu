import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/services/data_save.dart';
import 'package:vayu/widgets/heatMap.dart';
import 'package:vayu/utils/qualityDefine.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class PollutionData {
  final LatLng location;
  final double value;

  PollutionData(this.location, this.value);
}

class _MapScreenState extends State<MapScreen> {
  LatLng _initialLocation = LatLng(27.7172, 85.3240);
  MapController _mapController = MapController();
  bool _locationPermissionGranted = false;
  List<LatLng> _routeLocations = [];
  List<PollutionData>? _pollutionData = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkGps();
    _getCurrentLocation();
    _fetchPollutionData();
    // _startPeriodicLocationUpdates();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: _initialLocation,
              zoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _initialLocation,
                    width: 80,
                    height: 80,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 50.0,
                    ),
                  ),
                  // Add markers for route locations if needed
                ],
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routeLocations,
                    strokeWidth: 4.0,
                    color: Colors.blue,
                    isDotted: true,
                  ),
                ],
              ),
              // Custom paint layer for heatmap

              CustomPaint(
                size: Size(double.infinity, double.infinity),
                painter: HeatmapPainter(_pollutionData, getColorForPollution),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
