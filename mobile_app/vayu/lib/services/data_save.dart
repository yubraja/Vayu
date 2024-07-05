import 'dart:math';
import 'package:vayu/config/sqflite_config.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/models/pollution_data.dart';

class DataSave {
  Random random = Random();

  // Method to save sensor data locally
  Future<void> saveData(double? lat, double? lng, double? altitude, String? pm,
      String? temp, String? hum) async {
    UserData userData = UserData(
      latitude: lat ?? 0,
      longitude: lng ?? 0,
      altitude: altitude ?? 0,
      pm: pm ?? '',
      humidity: hum ?? '',
      tempInCelsius: temp ?? '',
      time: DateTime.now(),
    );

    await DataProvider.writeTable(userData);
    print('Data saved locally successfully');
  }

  // Method to retrieve saved locations as a list of LatLng objects
  Future<List<LatLng>> getSavedLocations() async {
    List<UserData> users = await DataProvider.readTable();
    return users.map((user) => LatLng(user.latitude, user.longitude)).toList();
  }

  // Method to retrieve saved PM data as a list of doubles
  Future<List<double>> getSavedData() async {
    List<UserData> users = await DataProvider.readTable();
    return users.map((user) => double.parse(user.pm)).toList();
  }

  // Method to calculate distance between two LatLng points in meters
  double calculateDistance(LatLng point1, LatLng point2) {
    final Distance distance = Distance();
    return distance.as(LengthUnit.Meter, point1, point2);
  }

  // Method to retrieve and process pollution data
  Future<List<PollutionData>> getPollutionData() async {
    List<UserData> users = await DataProvider.readTable();
    List<PollutionData> pollutionData = users
        .map((user) => PollutionData(
              latitude: user.latitude,
              longitude: user.longitude,
              value: double.parse(user.pm),
            ))
        .toList();

    List<PollutionData> averagedPollutionData = [];

    // Process data to average PM values for locations within 50 meters
    while (pollutionData.isNotEmpty) {
      PollutionData baseData = pollutionData.removeAt(0);
      List<PollutionData> nearbyData = [];

      pollutionData.removeWhere((data) {
        if (calculateDistance(LatLng(baseData.latitude, baseData.longitude),
                LatLng(data.latitude, data.longitude)) <=
            50) {
          nearbyData.add(data);
          return true;
        }
        return false;
      });

      nearbyData.add(baseData);

      double avgPm =
          nearbyData.map((data) => data.value).reduce((a, b) => a + b) /
              nearbyData.length;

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
