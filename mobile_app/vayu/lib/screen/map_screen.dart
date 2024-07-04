import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/services/data_save.dart';
import 'package:vayu/services/sensors_data.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:vayu/utils/functions.dart';
import 'package:vayu/utils/qualityDefine.dart';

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
  LatLng? _pointLocation;
  List<CircleMarker> circleMarkers = [];

  SensorDataFetcher _sensorDataFetcher = SensorDataFetcher();

  @override
  void initState() {
    super.initState();
    checkGps(context);
    _getCurrentLocation();
    _fetchPollutionDataForVisibleArea();

    // Listen for map view changes
    _mapController.mapEventStream.listen((event) {
      _fetchPollutionDataForVisibleArea();
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchPollutionDataForVisibleArea() async {
    if (!mounted) return;

    final bounds = _mapController.bounds!;
    final northWest = bounds.northWest;
    final southEast = bounds.southEast;

    try {
      // Fetch pollution data for the visible area
      List<PollutionData> pollutionData =
          await _sensorDataFetcher.getPollutionDataWithinBounds(
        northWest.latitude,
        northWest.longitude,
        southEast.latitude,
        southEast.longitude,
      );

      List<CircleMarker> circles = [];

      for (var data in pollutionData) {
        // Calculate circle radius based on pollution value
        double radius = calculateRadiusForZoom(_mapController.zoom);
        Color color = getColorForPollutionIndex(data.value);

        // Create circle marker
        CircleMarker circleMarker = CircleMarker(
          point: LatLng(data.latitude, data.longitude),
          radius: radius,
          color: color.withOpacity(0.6), // Adjust opacity as needed
        );

        circles.add(circleMarker);
      }

      setState(() {
        _pollutionData = pollutionData;
        circleMarkers = circles;
      });
    } catch (e) {
      print('Error fetching pollution data: $e');
      // Handle error as needed
    }
  }

// Function to calculate average pollution value for a list of pollution data
  double _calculateAveragePollutionValue(List<PollutionData> data) {
    if (data.isEmpty) return 0;

    double totalValue = 0;
    for (var item in data) {
      totalValue += item.value;
    }

    return totalValue / data.length;
  }


  // Function to calculate circle radius based on zoom level
  double calculateRadiusForZoom(double zoom) {
    // Example implementation: Adjust radius based on zoom level
    // This is a simplistic example, adjust as per your requirement
    double baseRadius = 1000; // Base radius in meters at zoom level 0

    // Example: Linear scaling of radius based on zoom level
    return baseRadius / (zoom + 1);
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

      _fetchRouteData();
    } catch (e) {
      print("Error getting current location: $e");
      CustomToast.showErrorMsg(
          'Error getting current location. Please try again.');
    }
  }

  Future<void> _fetchRouteData() async {
    DataSave dataSave = DataSave();
    List<LatLng> locations = await dataSave.getSavedLocations();
    setState(() {
      _routeLocations = locations;
    });
  }

  void _startPeriodicLocationUpdates() {
    _timer = Timer.periodic(Duration(seconds: 30), (timer) async {
      await _getCurrentLocation();
    });
  }

  Future<String> _getPlaceName(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return getAddress(place);
      } else {
        return "Unknown Location";
      }
    } catch (e) {
      print('Error getting place name: $e');
      return "Unknown Location";
    }
  }

  void _addFavoriteLocation() async {
    LatLng? locationToAdd;

    if (_searchLocationVal != null) {
      locationToAdd = _searchLocationVal;
    } else if (_pointLocation != null) {
      locationToAdd = _pointLocation;
    } else {
      locationToAdd = _initialLocation;
    }

    String locationName = _searchController.text.isNotEmpty
        ? _searchController.text
        : await _getPlaceName(locationToAdd!.latitude, locationToAdd.longitude);

    bool shouldAdd = await showAddFavoriteDialog(
      searchLocationName: locationName,
      initialLat: locationToAdd!.latitude,
      initialLng: locationToAdd.longitude,
      context: context,
    );

    if (shouldAdd) {
      try {
        await TokenStorage.saveFavoriteLocation(FavoriteLocations(
          locationName: locationName,
          lat: locationToAdd.latitude,
          lng: locationToAdd.longitude,
        ));

        setState(() {
          _favoriteLocations.add(locationToAdd!);
        });

        CustomToast.showSuccessMsg('Location added to favorites');
      } catch (e) {
        print('Error saving favorite location: $e');
        CustomToast.showErrorMsg('Failed to add location to favorites');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                onTap: (tapPosition, point) {
                  setState(() {
                    _pointLocation = point;
                  });
                },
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
                      child: Container(
                        child: Icon(
                          Icons.location_on,
                          color: kPrimaryColor,
                          size: 50.0,
                        ),
                      ),
                    ),
                    if (_pointLocation != null)
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _pointLocation!,
                        child: Container(
                          child: Icon(
                            Icons.location_on,
                            color: Colors.blue,
                            size: 50,
                          ),
                        ),
                      ),
                    if (_searchLocationVal != null)
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _searchLocationVal!,
                        child: Container(
                          child: Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 50.0,
                          ),
                        ),
                      ),
                    ..._favoriteLocations
                        .map(
                          (loc) => Marker(
                            width: 80.0,
                            height: 80.0,
                            point: loc,
                            child: Container(
                              child: Icon(
                                Icons.favorite,
                                color: Colors.red,
                                size: 50.0,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ],
                ),
                CircleLayer(
                  circles: circleMarkers,
                ),
                MarkerLayer(
                  markers: buildPollutionMarkers(_pollutionData),
                ),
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
}
