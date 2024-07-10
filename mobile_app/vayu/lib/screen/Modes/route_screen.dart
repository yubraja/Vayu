import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/services/data_save_api.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:vayu/utils/functions.dart';

class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({Key? key}) : super(key: key);

  @override
  _RouteMapScreenState createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  LatLng? _initialLocation;
  LatLng? _finalLocation;
  LatLng? _tempLocation;
  bool _isSettingInitial = true;
  final MapController _mapController = MapController();
  final TextEditingController _initialLocationController =
      TextEditingController();
  final TextEditingController _finalLocationController =
      TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  List<Location> _locationSuggestions = [];
  bool _isLoading = false;

  @override
  void initState() {
    Future.delayed(const Duration(seconds: 0)).then((_) {
      showModalBottomSheet(
        context: context,
        builder: (context) => _buildLocationModal(),
      );
    });
    super.initState();
  }

  Future<void> _searchLocation(String query, bool isInitial) async {
    try {
      List<Location> locations = await locationFromAddress(query.trim());
      setState(() {
        _locationSuggestions = locations;
        _isSettingInitial = isInitial;
      });
    } catch (e) {
      print('Error searching location: $e');
    }
  }

  Future<void> getAddressHere(LatLng latLng, bool isInitial) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      String name = getAddress(placemarks[0]);
      setState(() {
        if (isInitial) {
          _initialLocationController.text = name;
        } else {
          _finalLocationController.text = name;
        }
      });
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  void onConfirmLocation() async {
    if (_initialLocation == null || _finalLocation == null) {
      CustomToast.showErrorMsg(
          'Please select both initial and final locations');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final val = await DataSaveApi().createRoute(
      _initialLocationController.text.isEmpty
          ? 'Unnamed Location'
          : _initialLocationController.text,
      _finalLocationController.text.isEmpty
          ? 'Unnamed Location'
          : _finalLocationController.text,
      _descriptionController.text,
      _initialLocation!,
      _finalLocation!,
    );

    if (val) {
      Navigator.pushNamed(context, '/ble_screen',
          arguments: {'initial': _initialLocation, 'final': _finalLocation});
      CustomToast.showSuccessMsg('Successfully added');
    } else {
      CustomToast.showErrorMsg('Error while adding the route');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _selectLocation(Location location) {
    setState(() {
      if (_isSettingInitial) {
        _initialLocation = LatLng(location.latitude, location.longitude);
        _initialLocationController.text =
            "${location.latitude}, ${location.longitude}";
      } else {
        _finalLocation = LatLng(location.latitude, location.longitude);
        _finalLocationController.text =
            "${location.latitude}, ${location.longitude}";
      }
      _mapController.move(LatLng(location.latitude, location.longitude), 15.0);
      _locationSuggestions = [];
    });
  }

  void _setTempLocationFromTap(LatLng latLng) {
    setState(() {
      _tempLocation = latLng;
    });
  }

  void _confirmLocation() async {
    if (_tempLocation != null) {
      if (_isSettingInitial) {
        _initialLocation = _tempLocation;
        await getAddressHere(_initialLocation!, true);
        _isSettingInitial = false;
      } else {
        _finalLocation = _tempLocation;
        await getAddressHere(_finalLocation!, false);
      }
      setState(() {
        _tempLocation = null;
      });
    }
  }

  List<LatLng> _getRoutePoints() {
    if (_initialLocation != null && _finalLocation != null) {
      return [_initialLocation!, _finalLocation!];
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: const LatLng(27.7172, 85.3240), // Default center
              zoom: 13.0,
              onTap: (tapPosition, point) {
                _setTempLocationFromTap(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.vayu',
              ),
              MarkerLayer(
                markers: [
                  if (_initialLocation != null)
                    Marker(
                      width: 80.0,
                      height: 80.0,
                      point: _initialLocation!,
                      child: const Icon(
                        Icons.location_on,
                        color: kPrimaryColor,
                        size: 50.0,
                      ),
                    ),
                  if (_finalLocation != null)
                    Marker(
                      width: 80.0,
                      height: 80.0,
                      point: _finalLocation!,
                      child: const Icon(
                        Icons.flag,
                        color: kPrimaryColor,
                        size: 50.0,
                      ),
                    ),
                  if (_tempLocation != null)
                    Marker(
                      width: 80.0,
                      height: 80.0,
                      point: _tempLocation!,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.grey,
                        size: 50.0,
                      ),
                    ),
                ],
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _getRoutePoints(),
                    strokeWidth: 4.0,
                    color: kPrimaryColor,
                  ),
                ],
              ),
            ],
          ),
          if (_initialLocation != null && _finalLocation != null)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Align(
                alignment: Alignment.bottomRight,
                child: FloatingActionButton(
                  heroTag: 'confirmLocationBtn',
                  backgroundColor: kPrimaryColor,
                  onPressed: onConfirmLocation,
                  child: const Icon(
                    Icons.done,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          if (_tempLocation != null)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Align(
                alignment: Alignment.topRight,
                child: FloatingActionButton(
                  heroTag: 'tempLocationBtn',
                  backgroundColor: kPrimaryColor,
                  onPressed: _confirmLocation,
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Align(
              alignment: _initialLocation != null && _finalLocation != null
                  ? Alignment.bottomLeft
                  : Alignment.bottomRight,
              child: FloatingActionButton(
                heroTag: 'addLocationBtn',
                backgroundColor: kPrimaryColor,
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => _buildLocationModal(),
                  );
                },
                child: const Icon(
                  Icons.add_location,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationModal() {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLocationInputField(
                _initialLocationController, 'Initial Location', true),
            const SizedBox(height: 10),
            _buildLocationInputField(
                _finalLocationController, 'Final Location', false),
            const SizedBox(height: 10),
            // _buildLocationSuggestions(),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                fillColor: Colors.white,
                labelText: 'Route Description',
                hintText: 'Enter a description for the route',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Save Locations'),
            ),
            const SizedBox(
              height: 10,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInputField(
      TextEditingController controller, String hint, bool isInitial) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: hint,
          fillColor: Colors.white,
          border: InputBorder.none,
        ),
        onChanged: (value) => _searchLocation(value, isInitial),
      ),
    );
  }

  // Widget _buildLocationSuggestions() {
  //   return _locationSuggestions.isEmpty
  //       ? Container()
  //       : ListView.builder(
  //           shrinkWrap: true,
  //           itemCount: _locationSuggestions.length,
  //           itemBuilder: (context, index) {
  //             Location location = _locationSuggestions[index];
  //             return ListTile(
  //               title: Text('${location.latitude}, ${location.longitude}'),
  //               onTap: () => _selectLocation(location),
  //             );
  //           },
  //         );
  // }
}
