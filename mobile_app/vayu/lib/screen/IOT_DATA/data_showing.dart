import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:vayu/config/constant.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/screen/IOT_DATA/components/favorite_container.dart';
import 'package:vayu/screen/IOT_DATA/components/functions.dart';
import 'package:vayu/services/data_load.dart';
import 'package:vayu/services/sensors_data.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/functions.dart';
import 'package:vayu/utils/qualityDefine.dart';
import 'package:vayu/utils/shimmer_list.dart';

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

  print('Favorite locations');
  for (var loc in favoriteLocationsFromStorage) {
    print(loc.lat);
    print(loc.lng);
    print(loc.locationName);
  }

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
   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();


  @override
  void initState() {
    super.initState();
        _initializeNotifications();

    fetchSensorData(-10, -10);
    _futureUser = getUser();
    getFavoriteLocations().then((value) {
      favoriteLocations = value;
    });
  }

    void _initializeNotifications() {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('app_icon');
    
    const InitializationSettings initializationSettings =
        InitializationSettings(
            android: initializationSettingsAndroid,
           );
    flutterLocalNotificationsPlugin.initialize(initializationSettings);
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
      Map<String, dynamic> sensorData =
          await _sensorDataFetcher.fetchDataValuesWithinRadius(
              latitude, longitude, 100); // Adjust radius here

      // Extract sensor data and update UI
      setState(() {
        pmValue = sensorData['pmvalue'] ?? 0.0;
        tempValue = sensorData['temperature'] ?? 0.0;
        humidityValue = sensorData['humidity'] ?? 0.0;
        status = QualityDefine(pmValue).keys.first;

        // Parse timestamp from API data
        if (sensorData['timestamp'] != null) {
          // Assuming 'timestamp' is a string in ISO 8601 format
          DateTime latestTime = DateTime.parse(sensorData['timestamp']);
          lastUpdated = latestTime;
          lastUpdate = DateFormat('MMMM dd, yyyy').format(latestTime);
        } else {
          lastUpdated = null;
          lastUpdate = 'Unknown';
        }
      });

            showNotificationBasedOnQuality(pmValue);

    } catch (e) {
      print('Error fetching sensor data: $e');
      // Handle error as needed
    }
  }
  void showNotificationBasedOnQuality(double pmValue) {
    // Define thresholds based on your air quality categories
    if (pmValue <= 12.0 || (pmValue > 12.0 && pmValue <= 35.4)) {
      _showNotification(
          title: 'Air Quality Notification',
          body: 'Current air quality is good to moderate.');
    } else if (pmValue > 55.4) {
      _showNotification(
          title: 'Air Quality Alert',
          body: 'Air quality has reached unhealthy levels.');
    }
  }


    Future<void> _showNotification(
      {required String title, required String body}) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'sensor_data_notifications',
      'Sensor Data Notifications',
      channelDescription:       'Notifications for sensor data changes',
      playSound: true,

      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      title,
      body,
      platformChannelSpecifics,
      payload: 'sensor_data',
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<User?>(
          future: _futureUser,
          builder: (ctx, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const ShimmerList();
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
                              colors: [
                                QualityDefine(pmValue).values.first,
                                QualityDefine(pmValue).values.first
                              ],
                            ),
                          ),
                        ),
                        Container(
                          height: 140,
                          width: MediaQuery.of(context).size.width / 1.2,
                          decoration: BoxDecoration(
                            color: QualityDefine(pmValue).values.first,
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
                            child: FavoriteContainer(
                                favoriteLocations: favoriteLocations)),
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
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.7,
                                child: Text(
                                  'Hi ${user.firstName} ${user.lastName} 👋',
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleMedium,
                                ),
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
}
