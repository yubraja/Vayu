import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/services/data_save.dart';
import '../config/sqflite_config.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng _initialLocation = LatLng(27.7172, 85.3240);
  MapController _mapController = MapController();

  // ignore: unused_field
  bool _locationPermissionGranted = false;

  List<LatLng> location = [];

  @override
  void initState() {
    super.initState();

    //uncomment this for work
    _checkGps();
    _getCurrentLocation();
    // UserProvider.createTable();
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

//provides location permission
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



//unlike the previous version, this version will save the data in the database 
      // DataSave dataSave = DataSave();
      // dataSave.saveData(
      //   position.latitude,
      //   position.longitude,
      // );

      ///write into the table after getting the location

      //     UserProvider.writeTable(
      //       UserData(latitude: 0, longitude: 1, altitude: 2, pm: 87.51, humidity: 0.8, tempInCelsius: 34)
      // );

      // Move the map to the new location
      _mapController.move(_initialLocation, _mapController.zoom);
    } catch (e) {
      print("Error getting current location: $e");
    }
  }

  void getData() async {
    List<UserData> users = await UserProvider.readTable();
    for (var user in users) {
      print(users);
    }
  }

  @override
  Widget build(BuildContext context) {
    // _getCurrentLocation();
    getData();

    return Container(
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
                initialCenter: _initialLocation, initialZoom: 13.0, zoom: 17),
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
                    child: const Icon(Icons.location_pin),
                  ),
                  ...location.map(
                    (element) => Marker(
                      point: element,
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
              //adding circle to the map
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: const LatLng(26.8065, 87.2846), // center of 't Gooi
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
