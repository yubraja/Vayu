import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:vayu/config/constant.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/screen/IOT_DATA/components/functions.dart';
import 'package:vayu/screen/IOT_DATA/favorites_more.dart';
import 'package:vayu/services/data_load.dart';
import 'package:vayu/services/sensors_data.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/functions.dart';
import 'package:vayu/utils/qualityDefine.dart';

Future<User?> getUser() async {
  User? user = await TokenStorage.getUser();

  if (user == null) {
    user = await DataLoad().fetchUser(context);
  }

  await getCurrentPosition();

  return user;
}

String? currentLocationName;
double? currentAqiValue;
double? currentLat;
double? currentLong;

Future<void> getCurrentPosition() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Test if location services are enabled.
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    // Location services are not enabled, do something
    print('Location services are disabled.');
    return;
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      // Permissions are denied, do something
      print('Location permissions are denied.');
      return;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    // Permissions are denied forever, do something
    print(
        'Location permissions are permanently denied, we cannot request permissions.');
    return;
  }

  try {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    currentLat = position.latitude;
    currentLong = position.longitude;

    print(currentLat);
    print(currentLong);

    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);
    Placemark place = placemarks[0];
    currentLocationName = getAddress(place);
  } catch (e) {
    print('Error getting current position: $e');
  }
}

Future<List<FavoriteLocations>> getFavoriteLocations() async {
  List<FavoriteLocations> favoriteLocationsFromStorage =
      await TokenStorage.getFavoriteLocations();

  return favoriteLocationsFromStorage;
}
//fetch favorite Locations  from token storage and their aqi values from the api

//fetch the current location of the user

//get location name and aqi value

//get the status of the aqi value

class DataShowing extends StatefulWidget {
  const DataShowing({super.key});

  @override
  State<DataShowing> createState() => _DataShowingState();
}

class _DataShowingState extends State<DataShowing> {
  double pmValue = 0.0;

  double tempValue = 0.0;

  double humidityValue = 0.0;

  DateTime? lastUpdated;

  String lastUpdate = 'No Info Available';

  String? status;
  final String msg = "Check Your Air Quality Today";

  SensorDataFetcher _sensorDataFetcher = SensorDataFetcher();
  late Future<User?> _futureUser;

  List<FavoriteLocations> favoriteLocations = [];

  @override
  void initState() {
    super.initState();
    fetchSensorData(-10, -10);
    _futureUser = getUser();
    getFavoriteLocations().then((value) {
      favoriteLocations = value;
    });
  }

  Future<void> fetchSensorData(double latitude, double longitude) async {
    try {
      if (latitude == -10 && longitude == -10) {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        latitude = position.latitude;
        longitude = position.longitude;
      }

      // Make API call using SensorDataFetcher
      Map<String, dynamic> sensorData = await _sensorDataFetcher
          .fetchDataValuesWithinRadius(latitude, longitude, 0.1);

      setState(() {
        pmValue = sensorData['pressure'] ?? 0.0;
        tempValue = sensorData['temperature'] ?? 0.0;
        humidityValue = sensorData['humidity'] ?? 0.0;
        status = QualityDefine(pmValue).keys.first;

        if (sensorData['timeLastUpdated'] != null) {
          lastUpdated = DateTime.parse(sensorData['timeLastUpdated']);
          lastUpdate = DateFormat('MMMM dd, yyyy').format(lastUpdated!);
        }
      });
    } catch (e) {
      print('Error fetching sensor data: $e');
      // Handle error as needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<User?>(
          future: _futureUser,
          builder: (ctx, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return const Center(
                child: Text('An error occurred'),
              );
            } else if (snapshot.hasData) {
              final user = snapshot.data!;
              return SingleChildScrollView(
                child: Stack(
                  children: <Widget>[
                    Column(
                      children: [
                        Container(
                          height: 220,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0084, 0.9565],
                              colors: [backgroundColor, backgroundColor],
                            ),
                          ),
                        ),
                        Container(
                          height: 140,
                          width: MediaQuery.of(context).size.width / 1.2,
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.grey,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              )
                            ],
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text('Last Update at $lastUpdate',
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .bodyMedium),
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          height: 390,
                          width: MediaQuery.of(context).size.width / 1.1,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.grey,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              )
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Favorite',
                                        style: Theme.of(context)
                                            .primaryTextTheme
                                            .titleSmall),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(
                                            255, 223, 239, 223),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: greenColor),
                                      ),
                                      child: GestureDetector(
                                        onTap: () => Navigator.pushNamed(
                                            ctx, '/favorites_more'),
                                        child: const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Text(
                                              '  See All ',
                                              style: TextStyle(
                                                  color: greenColor,
                                                  fontSize: 15),
                                            ),
                                            Icon(Icons.arrow_right_alt_outlined,
                                                color: greenColor, size: 22),
                                          ],
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                favoriteLocations.isEmpty
                                    ? Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 120),
                                        child: Text(
                                          'No favorite locations',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      )
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: 10,
                                          mainAxisSpacing: 10,
                                        ),
                                        itemCount: favoriteLocations.length > 4
                                            ? 4
                                            : favoriteLocations.length,
                                        itemBuilder: (context, index) {
                                          final location =
                                              favoriteLocations[index];
                                          return FutureBuilder(
                                            future: fetchSensorDataForLocation(
                                                location),
                                            builder: (ctx, snapshot) {
                                              if (snapshot.connectionState ==
                                                  ConnectionState.waiting) {
                                                return Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                );
                                              } else if (snapshot.hasError) {
                                                return Center(
                                                  child: Text(
                                                      'Error loading data for ${location.locationName}'),
                                                );
                                              } else if (snapshot.hasData) {
                                                final sensorData =
                                                    snapshot.data!;
                                                return cardContainer(
                                                  location.locationName,
                                                  sensorData['pressure'],
                                                );
                                              } else {
                                                return Center(
                                                  child: Text(
                                                      'No data available for ${location.locationName}'),
                                                );
                                              }
                                            },
                                          );
                                        },
                                      ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        )
                      ],
                    ),
                    Positioned(
                      top: 40,
                      left: 20,
                      right: 20,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hi ${user.firstName} ${user.lastName} 👋',
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .titleMedium,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                msg,
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .bodyMedium,
                              ),
                            ],
                          ),
                          const CircleAvatar(
                            radius: 22,
                            backgroundImage:
                                AssetImage('assets/images/profile.jpg'),
                          )
                        ],
                      ),
                    ),
                    Positioned(
                      top: 130,
                      left: 20,
                      right: 20,
                      child: Center(
                        child: Column(
                          children: [
                            Container(
                              height: 190,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.grey,
                                    blurRadius: 10,
                                    offset: Offset(0, 5),
                                  )
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 20,
                                  left: 16,
                                  bottom: 10,
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Icon(
                                                  Icons.location_on_outlined,
                                                  color: Colors.grey,
                                                ),
                                                SizedBox(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.27,
                                                  child: Text(
                                                    softWrap: true,
                                                    currentLocationName != null
                                                        ? currentLocationName!
                                                        : 'Your Location',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.grey),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              status ?? 'Undefined',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            progressCircle(pmValue),
                                            const SizedBox(width: 15),
                                            progressCircle(pmValue),
                                            IconButton(
                                              icon: const Icon(
                                                size: 18,
                                                Icons.info_outlined,
                                                color: Colors.grey,
                                              ),
                                              onPressed: () {},
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Click the bell icon to get notification',
                                          style: TextStyle(
                                              fontSize: 12,
                                              overflow: TextOverflow.ellipsis),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.notification_add_outlined,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {},
                                        )
                                      ],
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.only(left: 0, right: 0),
                                      child: Divider(
                                        color: Colors.grey,
                                        thickness: 1,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        iconVal(
                                            icon: Icons.thermostat_outlined,
                                            value:
                                                '${tempValue.toStringAsFixed(1)}°C'),
                                        iconVal(
                                            icon: Icons.water_drop_outlined,
                                            value:
                                                '${humidityValue.toStringAsFixed(1)}%'),
                                        iconVal(
                                            icon: Icons.wb_sunny_outlined,
                                            value: temperature(tempValue))
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const Center(child: Text('No data found'));
          }),
    );
  }

  Future<Map<String, dynamic>> fetchSensorDataForLocation(
      FavoriteLocations location) async {
    try {
      // Fetch sensor data for the location using its latitude and longitude
      return await _sensorDataFetcher.fetchDataValuesWithinRadius(
          location.lat, location.lng, 0.1);
    } catch (e) {
      print('Error fetching sensor data for ${location.locationName}: $e');
      throw e; // Propagate the error for handling
    }
  }
}
