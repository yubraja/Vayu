import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:vayu/config/constant.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/data_load.dart';
import 'package:vayu/services/sensors_data.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/qualityDefine.dart';

Future<User?> getUser() async {
  User? user = await TokenStorage.getUser();

  if (user == null) {
    user = await DataLoad().fetchUser();
  }

  await getCurrentPosition();

  return user;
}

String? currentLocationName;
double? currentAqiValue;
double? currentLat;
double? currentLong;

Future<void> getCurrentPosition() async {
  try {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    currentLat = position.latitude;
    currentLong = position.longitude;

    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);
    Placemark place = placemarks[0];
    currentLocationName = '${place.locality}';
  } catch (e) {
    print('Error getting current position: $e');
  }
}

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
      setState(() {
        favoriteLocations = value;
      });
    });
  }
  Future<Map<String, dynamic>> fetchSensorDataForLocation(
      FavoriteLocations location) async {
    return await _sensorDataFetcher.fetchDataValuesWithinRadius(
        location.lat, location.lng);
  }

  Future<List<FavoriteLocations>> getFavoriteLocations() async {
    return await TokenStorage.getFavoriteLocations();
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
          .fetchDataValuesWithinRadius(latitude, longitude);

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
            return const Center(child: Text('An error occurred'));
          } else if (snapshot.hasData) {
            final user = snapshot.data!;
            return SingleChildScrollView(
              child: Column(
                children: <Widget>[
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
                            style:
                                Theme.of(context).primaryTextTheme.bodyMedium),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    height: 310,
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
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Favorite',
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleSmall),
                              Container(
                                decoration: BoxDecoration(
                                  color:
                                      const Color.fromARGB(255, 223, 239, 223),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: greenColor),
                                ),
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      '  See All ',
                                      style: TextStyle(
                                          color: greenColor, fontSize: 15),
                                    ),
                                    Icon(Icons.arrow_right_alt_outlined,
                                        color: greenColor, size: 22),
                                  ],
                                ),
                              )
                            ],
                          ),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: favoriteLocations.length,
                            itemBuilder: (context, index) {
                              final location = favoriteLocations[index];
                              return FutureBuilder(
                                future: fetchSensorDataForLocation(location),
                                builder: (ctx, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  } else if (snapshot.hasError) {
                                    return Center(
                                      child: Text('Error'),
                                    );
                                  } else if (snapshot.hasData) {
                                    final sensorData = snapshot.data!;
                                    return cardContainer(
                                      location.locationName,
                                      sensorData['pressure'],
                                    );
                                  } else {
                                    return Center(child: Text('No data'));
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            );
          }
          return const Center(child: Text('No data found'));
        },
      ),
    );
  }


  Row iconVal({required IconData icon, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color.fromARGB(180, 0, 0, 0),
          size: 19,
        ),
        Text(
          ' $value',
          style: const TextStyle(
            fontSize: 14,
            color: Color.fromARGB(180, 0, 0, 0),
          ),
        ),
      ],
    );
  }

  Container cardContainer(String location, double aqi) {
    final String status = QualityDefine(aqi).keys.first;
    final Color color = QualityDefine(aqi).values.first;

    return Container(
      height: 110,
      width: 160,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 10,
            offset: Offset(0, 5),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(location, style: const TextStyle(fontSize: 12)),
            Text(
              status,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'AQI: ${aqi.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
