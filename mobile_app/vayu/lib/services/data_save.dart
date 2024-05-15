import 'dart:math';

import 'package:vayu/config/sqflite_config.dart';

class DataSave {
  Random random = Random();

  void saveData(double lat, double long) {
    double alt = random.nextInt(100) as double;
    double pm = random.nextInt(300) as double;
    double hum = random.nextInt(100) as double;
    double temp = random.nextInt(50) as double;

    UserData userData = UserData(
      latitude: lat.toDouble(),
      longitude: long.toDouble(),
      altitude: alt.toDouble(),
      pm: pm.toDouble(),
      humidity: hum.toDouble(),
      tempInCelsius: temp.toDouble(),
    );

    UserProvider.writeTable(userData);
    print('done');
  }
}
