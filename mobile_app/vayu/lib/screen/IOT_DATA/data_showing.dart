import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vayu/config/constant.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/provider/user_provider.dart'; // Assuming you have a user provider
import 'package:vayu/services/sensors_data.dart';

class DataShowing extends StatefulWidget {
  const DataShowing({Key? key}) : super(key: key);

  @override
  _DataShowingState createState() => _DataShowingState();
}

class _DataShowingState extends State<DataShowing> {
  double pmValue = 0.0;
  double tempValue = 0.0;
  double humidityValue = 0.0;
  String lastUpdate = '';

  SensorDataFetcher _sensorDataFetcher = SensorDataFetcher();

  @override
  void initState() {
    super.initState();
    fetchSensorData();
  }

  Future<void> fetchSensorData() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      double latitude = position.latitude;
      double longitude = position.longitude;

      // Make API call using SensorDataFetcher
      Map<String, double> sensorData = await _sensorDataFetcher
          .fetchDataValuesWithinRadius(latitude, longitude);

      setState(() {
        pmValue = sensorData['pressure'] ?? 0.0;
        tempValue = sensorData['temperature'] ?? 0.0;
        humidityValue = sensorData['humidity'] ?? 0.0;
        lastUpdate =
            DateTime.now().toString(); // Replace with actual last update time
      });
    } catch (e) {
      print('Error fetching sensor data: $e');
      // Handle error as needed
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    if (user == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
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
                      child: Text(
                        'Last Update at $lastUpdate',
                        style: Theme.of(context).primaryTextTheme.bodyMedium,
                      ),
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
                            Text(
                              'Favorite',
                              style:
                                  Theme.of(context).primaryTextTheme.titleSmall,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 223, 239, 223),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: greenColor),
                              ),
                              child: Row(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(child: cardContainer('Lalitpur', pmValue)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: cardContainer('Kathmandu', tempValue)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(
                                child:
                                    cardContainer('Bhaktapur', humidityValue)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: cardContainer('Pokhara',
                                    0.0)), // Replace with actual humidity value
                          ],
                        )
                      ],
                    ),
                  ),
                ),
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
                        style: Theme.of(context).primaryTextTheme.titleMedium,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Check Your Air Quality Today",
                        style: Theme.of(context).primaryTextTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage('assets/images/profile.jpg'),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          color: Colors.grey,
                                        ),
                                        Text(
                                          userProvider.currentLocationName ??
                                              'Your Location',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 14, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      "PM: ${pmValue.toStringAsFixed(1)} µg/m³", // Display PM value
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    progressCircle(
                                        pmValue), // Display PM progress circle
                                    const SizedBox(width: 15),
                                    progressCircle(
                                        tempValue), // Display temperature progress circle
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.info_outlined,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    // Handle info button tap
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  onPressed: () {
                                    // Handle notification button tap
                                  },
                                )
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.only(left: 0, right: 0),
                              child: Divider(
                                color: Colors.grey,
                                thickness: 1,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                iconVal(
                                    icon: Icons.thermostat_outlined,
                                    value: '${tempValue.toStringAsFixed(1)}°C'),
                                iconVal(
                                    icon: Icons.water_drop_outlined,
                                    value:
                                        '${humidityValue.toStringAsFixed(1)}%'),
                                iconVal(
                                    icon: Icons.wb_sunny_outlined,
                                    value: 'Sunny'),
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

  Widget progressCircle(double value) {
    return Container(
      height: 30,
      width: 30,
      child: CircularProgressIndicator(
        value: value / 100, // Assuming value is in percentage
        backgroundColor: Colors.grey[300],
        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        strokeWidth: 3,
      ),
    );
  }

  Widget cardContainer(String location, double value) {
    return Container(
      height: 100,
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              location,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'PM: ${value.toStringAsFixed(1)} µg/m³',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }



  // Container cardContainer(String location, double aqi) {
  //   final String status = QualityDefine(aqi).keys.first;
  //   final Color color = QualityDefine(aqi).values.first;

  //   return Container(
  //     height: 110,
  //     width: 160,
  //     decoration: BoxDecoration(
  //       color: color,
  //       borderRadius: BorderRadius.circular(15),
  //       boxShadow: const [
  //         BoxShadow(
  //           color: Colors.grey,
  //           blurRadius: 10,
  //           offset: Offset(0, 5),
  //         )
  //       ],
  //     ),
  //     child: Padding(
  //       padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Container(
  //             width: 79,
  //             height: 30,
  //             decoration: BoxDecoration(
  //               color: color,
  //               borderRadius: BorderRadius.circular(10),
  //               border: Border.all(color: Colors.white),
  //             ),
  //             child: Row(
  //               children: [
  //                 Text(
  //                   ' $aqi',
  //                   style: const TextStyle(
  //                       overflow: TextOverflow.ellipsis,
  //                       fontSize: 13,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.white),
  //                 ),
  //                 const Text(
  //                   ' PM2.5',
  //                   style: TextStyle(
  //                       fontSize: 8,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.white),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           const SizedBox(height: 10),
  //           Text(
  //             status,
  //             style: const TextStyle(
  //                 fontSize: 15,
  //                 fontWeight: FontWeight.w500,
  //                 color: Colors.white),
  //           ),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             children: [
  //               const Icon(Icons.location_on_outlined,
  //                   color: Colors.white, size: 13),
  //               Flexible(
  //                 child: Text(
  //                   ' $location',
  //                   overflow: TextOverflow.ellipsis,
  //                   style: const TextStyle(
  //                       fontSize: 11,
  //                       fontWeight: FontWeight.w300,
  //                       color: Colors.white),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

}
