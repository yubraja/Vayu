import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/constants.dart';

class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({Key? key}) : super(key: key);

  @override
  _RouteMapScreenState createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  @override
  void initState() {
    // TODO: implement initState

    Future.delayed(Duration(seconds: 0)).then((_) {
      showModalBottomSheet(
        context: context,
        builder: (context) => _buildLocationModal(),
      );
    });
    super.initState();
  }

  LatLng? _initialLocation;
  LatLng? _finalLocation;
  MapController _mapController = MapController();
  TextEditingController _initialLocationController = TextEditingController();
  TextEditingController _finalLocationController = TextEditingController();

  Future<void> _searchLocation(String query, bool isInitial) async {
    try {
      List<Location> locations = await locationFromAddress(query.trim());

      print(locations);
      if (locations.isNotEmpty) {
        Location location = locations.first;
        setState(() {
          if (isInitial) {
            _initialLocation = LatLng(location.latitude, location.longitude);
            _initialLocationController.text = query;
          } else {
            _finalLocation = LatLng(location.latitude, location.longitude);
            _finalLocationController.text = query;
          }
          _mapController.move(
              LatLng(location.latitude, location.longitude), 15.0);
        });
      }
    } catch (e) {
      print('Error searching location: $e');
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
      resizeToAvoidBottomInset:
          false, // prevent resizing the body when keyboard is displayed

      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(27.7172, 85.3240), // Default center
              initialZoom: 13.0,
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
                      child: Icon(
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
                      child: Icon(
                        Icons.flag,
                        color: kPrimaryColor,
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
          _initialLocation != null && _finalLocation != null
              ? Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: FloatingActionButton(
                      child: IconButton(
                          onPressed: null,
                          icon: Icon(
                            Icons.done,
                            color: Colors.white,
                          )),
                      backgroundColor: kPrimaryColor,
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/ble_screen', ),
                    ),
                  ),
                )
              : Container(),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Align(
              alignment: _initialLocation != null && _finalLocation != null
                  ? Alignment.bottomLeft
                  : Alignment.bottomRight,
              child: FloatingActionButton(
                backgroundColor: kPrimaryColor,
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => _buildLocationModal(),
                  );
                },
                child: Icon(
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
    return SingleChildScrollView(
      // Wrap with SingleChildScrollView
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLocationInputField(
                  _initialLocationController, 'Initial Location', true),
              const SizedBox(height: 10),
              _buildLocationInputField(
                  _finalLocationController, 'Final Location', false),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Close the bottom sheet and do something with the locations
                  Navigator.pop(context);
                  // Here you can handle the initial and final locations as needed
                },
                child: Text('Save Locations'),
              ),
            ],
          ),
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
          prefixIcon: Icon(Icons.search),
          hintText: hint,
          fillColor: Colors.white,
          border: InputBorder.none,
        ),
        onSubmitted: (value) => _searchLocation(value, isInitial),
      ),
    );
  }
}
