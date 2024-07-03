import 'dart:math';
import 'package:vayu/config/sqflite_config.dart';
import 'package:latlong2/latlong.dart';

class DataSave {
  Random random = Random();

  Future<void> saveData(double lat, double long) async {
    Random random = Random();
    double alt = random.nextInt(100).toDouble();
    double pm = random.nextInt(300).toDouble(); // Generate random PM value
    double hum = random.nextInt(100).toDouble();
    double temp = random.nextInt(50).toDouble();

    UserData userData = UserData(
      latitude: lat,
      longitude: long,
      altitude: alt,
      pm: pm,
      humidity: hum,
      tempInCelsius: temp,
      time: DateTime.now(),
    );

    await DataProvider.writeTable(userData);

    print(userData.pm);
    print('Data saved successfully');
  }

  Future<List<LatLng>> getSavedLocations() async {
    List<UserData> users = await DataProvider.readTable();
    List<LatLng> locations =
        users.map((user) => LatLng(user.latitude, user.longitude)).toList();
    return locations;
  }

  Future<List<double>> getSavedData() async {
    List<UserData> users = await DataProvider.readTable();
    List<double> data = users.map((user) => user.pm).toList();
    return data;
  }

  // Future<List<PollutionData>> getPollutionData() async {
  //   List<UserData> users = await DataProvider.readTable();
  //   List<PollutionData> pollutionData = users
  //       .map((user) =>
  //           PollutionData(LatLng(user.latitude, user.longitude), user.pm))
  //       .toList();
  //   print(pollutionData);
  //   return pollutionData;
  // }

  // Function to calculate the distance between two points
  double calculateDistance(LatLng point1, LatLng point2) {
    final Distance distance = Distance();
    return distance.as(LengthUnit.Meter, point1, point2);
  }

// Function to group locations within a 50-meter radius and average the pollution values
   Future<List<PollutionData>> getPollutionData() async {
    List<UserData> users = await DataProvider.readTable();
    List<PollutionData> pollutionData = users
        .map((user) => PollutionData(
            latitude: user.latitude, longitude: user.longitude, value: user.pm))
        .toList();

    List<PollutionData> averagedPollutionData = [];

    while (pollutionData.isNotEmpty) {
      PollutionData baseData = pollutionData.removeAt(0);
      List<PollutionData> nearbyData = [];

      // Find all data points within 50 meters of the base point
      pollutionData.removeWhere((data) {
        if (calculateDistance(LatLng(baseData.latitude, baseData.longitude),
                LatLng(data.latitude, data.longitude)) <=
            50) {
          nearbyData.add(data);
          return true;
        }
        return false;
      });

      // Include the base point in the averaging
      nearbyData.add(baseData);

      // Calculate the average pollution value
      double avgPm =
          nearbyData.map((data) => data.value).reduce((a, b) => a + b) /
              nearbyData.length;

      // Use the base point location for the averaged data
      LatLng avgLocation = LatLng(baseData.latitude, baseData.longitude);

      averagedPollutionData.add(PollutionData(
        latitude: avgLocation.latitude,
        longitude: avgLocation.longitude,
        value: avgPm,
      ));
    }

    return averagedPollutionData;
  }
}

class PollutionData {
  final double latitude;
  final double longitude;
  final double value;

  PollutionData(
      {required this.latitude, required this.longitude, required this.value});

  factory PollutionData.fromJson(Map<String, dynamic> json) {
    return PollutionData(
      latitude: json['position']['lati'],
      longitude: json['position']['lngi'],
      value: json['value'] != null ? json['value'].toDouble() : 0.0,
    );
  }
}

