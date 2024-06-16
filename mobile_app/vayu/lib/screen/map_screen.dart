import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/services/data_save.dart';

import 'package:geocoding/geocoding.dart';
import 'package:vayu/utils/customToast.dart';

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
  LatLng? _searchLocationVal;
  String _currentLocationName = '';

  List<LatLng> _favoriteLocations = [];
  bool _isSearchActive = false;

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

  Future<void> _searchLocation(String query) async {
    try {
      List<Location> locations = await locationFromAddress(query);

      if (locations.isNotEmpty) {
        Location location = locations.first;
        setState(() {
          _searchLocationVal = LatLng(location.latitude, location.longitude);
          _mapController.move(_searchLocationVal!, 18);
          _isSearchActive = true; // Set search active flag to true
        });
      }
    } catch (e) {
      print('Error searching location: $e');
      CustomToast.showErrorMsg('Error searching location. Please try again.');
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

  void _getCurrentLocationButtonPressed() {
    _searchLocationVal = null;
    _searchController.text = '';
    _isSearchActive = false; // Set search active flag to false
    _getCurrentLocation();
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

      if (!_isSearchActive) {
        setState(() {
          _initialLocation = LatLng(position.latitude, position.longitude);
          _locationPermissionGranted = true;
          _mapController.move(_initialLocation, _mapController.zoom);
        });
      }

      // Save current location data
      DataSave dataSave = DataSave();
      await dataSave.saveData(position.latitude, position.longitude);

      // Fetch route data to update the map
      _fetchRouteData();
    } catch (e) {
      print("Error getting current location: $e");
      CustomToast.showErrorMsg(
          'Error getting current location. Please try again.');
    }
  }

  Future<List<String>> _getAddress(double lat, double long) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat, long);
    Placemark place = placemarks[0];
    print(place.name);
    print(place.street);

    return [place.name ?? '', place.street ?? ''];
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

  void _addFavoriteLocation() async {
    LatLng? locationToAdd = _searchLocationVal ?? _initialLocation;

    bool shouldAdd = await _showAddFavoriteDialog();
    if (shouldAdd) {
      setState(() {
        _favoriteLocations.add(locationToAdd!);
      });
      CustomToast.showSuccessMsg('Location added to favorites');
    }
  }

  Future<bool> _showAddFavoriteDialog() async {
    final String _searchLocationName = _searchController.text.isNotEmpty
        ? _searchController.text
        : 'Current Location';

    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Add to Favorites'),
              content:
                  Text('Do you want to add $_searchLocationName to favorites?'),
              actions: <Widget>[
                TextButton(
                  child: Text('Cancel'),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                ),
                TextButton(
                  child: Text('Yes'),
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  },
                ),
              ],
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    print(_getAddress(_initialLocation.latitude, _initialLocation.longitude));
    return SafeArea(
      child: Scaffold(
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton(
              onPressed: _getCurrentLocationButtonPressed,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.location_on,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(height: 10),
            FloatingActionButton(
              onPressed: _addFavoriteLocation,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.favorite,
                color: Colors.red,
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _searchLocationVal ?? _initialLocation,
                initialZoom: 18,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                        color: kPrimaryColor,
                        size: 50.0,
                      ),
                    ),
                    if (_searchLocationVal != null)
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _searchLocationVal!,
                        child: Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 50.0,
                        ),
                      ),
                    ..._favoriteLocations
                        .map((loc) => Marker(
                              width: 80.0,
                              height: 80.0,
                              point: loc,
                              child: Icon(
                                Icons.favorite,
                                color: Colors.red,
                                size: 50.0,
                              ),
                            ))
                        .toList(),
                  ],
                ),
                CircleLayer(circles: _buildPollutionCircles()),
                MarkerLayer(markers: _buildPollutionMarkers()),
              ],
            ),
            Positioned(
              top: 5,
              left: 5,
              right: 5,
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 10, right: 10, top: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search for a location',
                        fillColor: Colors.white,
                        border: InputBorder.none,
                      ),
                      onSubmitted: (value) => _searchLocation(value),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // List<CircleMarker> _buildPollutionCircles() {
  //   if (_pollutionData == null) return [];

  //   return _pollutionData!.map((data) {
  //     return CircleMarker(
  //       point: data.location,
  //       color: _getColorForPollutionIndex(data.value).withOpacity(0.5),
  //       radius: 40.0,
  //       useRadiusInMeter: true,
  //     );
  //   }).toList();
  // }

  List<CircleMarker> _buildPollutionCircles() {
    if (_pollutionData == null) return [];

    return _pollutionData!.map((data) {
      return CircleMarker(
        point: data.location,
        color: _getColorForPollutionIndex(data.value).withOpacity(0.5),
        radius: 40.0,
        useRadiusInMeter: true,
      );
    }).toList();
  }

  List<Marker> _buildPollutionMarkers() {
    if (_pollutionData == null) return [];

    return _pollutionData!.map((data) {
      return Marker(
        width: 80.0,
        height: 80.0,
        point: data.location,
        child: Center(
          child: Text(
            data.value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 8,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }).toList();
  }

  Color _getColorForPollutionIndex(double index) {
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
