import 'dart:math';
import 'package:vayu/config/sqflite_config.dart';

class DataSave {
  Random random = Random();

  Future<void> saveData(double lat, double long) async {
    double alt = random.nextInt(100).toDouble();
    double pm = random.nextInt(300).toDouble();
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

    await UserProvider.writeTable(userData);
    print('Data saved successfully');
  }

  Future<void> showData() async {
    List<UserData> users = await UserProvider.readTable();
    for (var user in users) {
      print(
          'Lat: ${user.latitude}, Long: ${user.longitude}, Alt: ${user.altitude}, PM: ${user.pm}, Humidity: ${user.humidity}, Temp: ${user.tempInCelsius}, Sync: ${user.syncVal}, Time: ${user.time}');
    }
  }
}
