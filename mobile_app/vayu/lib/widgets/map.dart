import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng _initialLocation = const LatLng(26.8065, 87.2846);
  bool _locationPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    _checkGps();
    _getCurrentLocation();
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
    } catch (e) {
      print("Error getting current location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return  Container(
          child: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: _initialLocation,
                  initialZoom: 13.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _initialLocation,
                        width: 80,
                        height: 80,
                        child: Icon(Icons.location_pin),
                      ),
                    ],
                  ),
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: LatLng(26.8065, 87.2846), // center of 't Gooi
                        radius: 1000,
                        useRadiusInMeter: true,
                        color: Colors.red.withOpacity(0.1),
                        borderColor: Colors.red.withOpacity(0.7),
                        borderStrokeWidth: 2,
                      )
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
  }
}

