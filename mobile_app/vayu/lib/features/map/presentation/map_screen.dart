import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/core/models/favorite_location.dart';
import 'package:vayu/core/models/pollution_data.dart';
import 'package:vayu/features/map/domain/map_circle_radius.dart';
import 'package:vayu/features/map/presentation/widgets/search_location.dart';
import 'package:vayu/features/air_quality/data/map_sensor_repository.dart';
import 'package:vayu/shared/services/notification_service.dart';
import 'package:vayu/core/storage/secure_storage.dart';
import 'package:vayu/shared/widgets/app_toast.dart';
import 'package:vayu/shared/utils/geo_utils.dart';
import 'package:vayu/shared/utils/aqi_utils.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng _initialLocation = const LatLng(27.7172, 85.3240);
  MapController _mapController = MapController();
  bool _locationPermissionGranted = false;
  List<LatLng> _routeLocations = [];
  List<PollutionData?> _pollutionData = [];
  Timer? _timer;
  Timer? _debounceTimer;
  TextEditingController _searchController = TextEditingController();
  LatLng? _searchLocationVal;
  String _currentLocationName = '';
  List<LatLng> _favoriteLocations = [];
  bool _isSearchActive = false;
  LatLng? _pointLocation;
  List<CircleMarker> circleMarkers = [];
  double radius = 0;

  MapSensorData mapSensorData = MapSensorData();

  MapCircleRadiusCalculator _circleRadiusCalculator =
      MapCircleRadiusCalculator();
  List<LatLng> distributedPoints = [];
  Size? size;

  @override
  void initState() {
    super.initState();
    checkGps(context);

    getCurrentLocation();
    NotificationServices.startPeriodicNotifications(const Duration(minutes: 3));

    _getCurrentLocation();
    _searchController = TextEditingController(); // Add this line

    // Listen for map view changes
    _mapController.mapEventStream.listen((event) {
      _debounceUpdateDistributedPoints();
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    _timer?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Place initialization logic that depends on inherited widgets here
  }

  void _debounceUpdateDistributedPoints() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer =
        Timer(const Duration(milliseconds: 500), _updateDistributedPoints);
  }

  void _updateDistributedPoints() {
    // Get the visible bounds of the map
    LatLngBounds visibleBounds = _mapController.camera.visibleBounds;

    // Calculate the radius based on the zoom level and screen size
    radius = _circleRadiusCalculator.calculateRadius(
        _mapController.camera.zoom, size!.width, size!.height);

    // Generate equally distributed points within the visible bounds
    distributedPoints =
        _circleRadiusCalculator.generateEquallyDistributedPoints(
      visibleBounds,
      radius, // Use the calculated radius dynamically
      10, // Number of points you want
    );

    // Update the UI

    if (mounted) {
      setState(() {
        _fetchPollutionDataForVisibleArea();
      });
    }
  }

  Future<void> _fetchPollutionDataForVisibleArea() async {
    List<PollutionData?> tempPollutionData = [];
    for (var location in distributedPoints) {
      PollutionData? val = await mapSensorData.fetchDataValuesWithinRadius(
          location.latitude, location.longitude, radius);
      tempPollutionData.add(val);
    }

    if (mounted) {
      setState(() {
        _pollutionData = tempPollutionData;
      });
    }
  }

  Future<void> _searchLocation(String query) async {
    try {
      List<Location> locations = await locationFromAddress(query);

      if (locations.isNotEmpty) {
        Location location = locations.first;
        setState(() {
          _searchLocationVal = LatLng(location.latitude, location.longitude);
          _mapController.move(_searchLocationVal!, 18);
          _isSearchActive = true;
        });
      }
    } catch (e) {
      CustomToast.showErrorMsg('Error searching location. Please try again.');
    }
  }

  void _getCurrentLocationButtonPressed() {
    _searchLocationVal = null;
    _searchController.text = '';
    _isSearchActive = false;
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

      if (!_isSearchActive && mounted) {
        setState(() {
          _initialLocation = LatLng(position.latitude, position.longitude);
          _locationPermissionGranted = true;
          _mapController.move(_initialLocation, _mapController.zoom);
        });
      }

      // _fetchRouteData();
    } catch (e) {
      if (mounted) {
        CustomToast.showErrorMsg(
            'Error getting current location. Please try again.');
      }
    }
  }

  // Future<void> _fetchRouteData() async {
  //   DataSave dataSave = DataSave();
  //   List<LatLng> locations = await dataSave.getSavedLocations();
  //   setState(() {
  //     _routeLocations = locations;
  //   });
  // }

  Future<String> _getPlaceName(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        getAddress(placemarks[1]);
        getAddress(placemarks[2]);
        return getAddress(place);
      } else {
        return "Unknown Location";
      }
    } catch (e) {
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
        if (mounted) {
          setState(() {
            _favoriteLocations.add(locationToAdd!);
          });

          CustomToast.showSuccessMsg('Location added to favorites');
        }
      } catch (e) {
        if (mounted) {
          CustomToast.showErrorMsg('Failed to add location to favorites');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;

    return SafeArea(
      child: Scaffold(
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton(
              onPressed: _getCurrentLocationButtonPressed,
              backgroundColor: Colors.white,
              child: const Icon(Icons.location_on, color: kPrimaryColor),
            ),
            const SizedBox(height: 10),
            FloatingActionButton(
              onPressed: _addFavoriteLocation,
              backgroundColor: Colors.white,
              child: const Icon(Icons.favorite, color: Colors.red),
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
                      child: const Icon(
                        Icons.location_on,
                        color: kPrimaryColor,
                        size: 50.0,
                      ),
                    ),
                    if (_pointLocation != null)
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _pointLocation!,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.blue,
                          size: 50,
                        ),
                      ),
                    if (_searchLocationVal != null)
                      Marker(
                        width: 80.0,
                        height: 80.0,
                        point: _searchLocationVal!,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 50,
                        ),
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: _favoriteLocations.map((LatLng favLoc) {
                    return Marker(
                      width: 80.0,
                      height: 80.0,
                      point: favLoc,
                      child: IconButton(
                        icon: const Icon(Icons.location_pin),
                        color: Colors.green,
                        iconSize: 45,
                        onPressed: () {},
                      ),
                    );
                  }).toList(),
                ),
                if (_routeLocations.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routeLocations,
                        strokeWidth: 4.0,
                        color: kPrimaryColor,
                      ),
                    ],
                  ),
                CircleLayer(
                  circles: buildPollutionCircles(_pollutionData),
                ),
                MarkerLayer(
                  markers: buildPollutionMarkers(_pollutionData),
                ),
              ],
            ),
            Positioned(
              top: 0,
              left: 5,
              right: 5,
              child: Column( 
                children: [
                  Container(
                    margin: const EdgeInsets.only(left: 10, right: 10, top: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search for a location',
                        fillColor: Colors.white,
                        border: InputBorder.none,
                      ),
                      onTap: () async {
                        final selectedLocation = await showSearch(
                          context: context,
                          delegate: LocationSearchDelegate(),
                        );
                        if (selectedLocation != null &&
                            selectedLocation['location'] != null) {
                          setState(() {
                            _searchLocationVal = selectedLocation['location'];
                            _mapController.move(_searchLocationVal!, 18);
                            _isSearchActive = true;
                          });
                        }
                      },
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
