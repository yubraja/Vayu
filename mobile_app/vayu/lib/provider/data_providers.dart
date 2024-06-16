import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/config/sqflite_config.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/data_save.dart';

class DataProvider with ChangeNotifier {
  final DataSave _dataSave = DataSave();
  List<LatLng> _locations = [];
  List<double> _data = [];
  List<PollutionData> _pollutionData = [];
  List<UserData> _userData = [];

  List<LatLng> get locations => _locations;
  List<double> get data => _data;
  List<PollutionData> get pollutionData => _pollutionData;

  Future<void> putData(double lat, double long, double altitude, double pm, double humidity, double tempInCelsius) async {
    _userData.add(UserData(
      latitude: lat,
      longitude: long,
      altitude: 0,
      pm: 0,
      humidity: 0,
      tempInCelsius: 0,
      time: DateTime.now(),
    ));
  }

  Future<void> fetchData() async {
    _locations = await _dataSave.getSavedLocations();
    _data = await _dataSave.getSavedData();
    _pollutionData = await _dataSave.getPollutionData();
    notifyListeners();
  }
}
