import 'dart:convert';
import 'dart:io';
import 'package:latlong2/latlong.dart';
import 'package:vayu/config/sqflite_config.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/routes.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:http/http.dart' as http;
import 'data_save.dart';

class DataSaveApi {
  final String _baseUrl = ApiConstants.baseUrl;
  static final DataSaveApi _instance = DataSaveApi._internal();
  String? _token;

  User? user;
  

  DataSaveApi._internal();

  factory DataSaveApi() {
    return _instance;
  }

  Future<void> _ensureToken() async {
    if (_token == null) {
      _token = await TokenStorage.getAccessToken();
      user = await TokenStorage.getUser();
      print('Fetched Token: $_token');
      if (_token == null) {
        throw Exception('Failed to fetch token');
      }
    }
  }

  Future<bool> createRoute(String startPlace, String finishPlace,
      String description, LatLng startLoc, LatLng finishLoc) async {
    try {
      await _ensureToken();
      if (_token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse(_baseUrl + '/routes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          "start": startPlace,
          "finish": finishPlace,
          "description": description
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final jsonDecoded = jsonDecode(response.body);
        final _id = jsonDecoded['_id'];
        await TokenStorage.saveRouteID(_id, startLoc.latitude,
            startLoc.longitude, finishLoc.latitude, finishLoc.longitude);
        return true;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
        throw Exception('Unauthorized: Token Invalid');
      } else if (response.statusCode == 403) {
        throw Exception('Forbidden: ${response.body}');
      } else {
        throw Exception('Failed to create route on server');
      }
    } catch (e) {
      print('Error creating route: $e');
      throw e;
    }
  }

  Future<bool> saveDataToAPI({
    double? lat,
    double? lng,
    double? altitude,
    String? pm,
    String? temp,
    String? hum,
  }) async {
    try {
      await _ensureToken();
      Routes? route = await TokenStorage.getRouteID();

      if (_token == null) {
        throw Exception('No token found');
      }

      final Map<String, dynamic> body = {
        "lati": lat ?? 0,
        "lngi": lng ?? 0,
        "alti": altitude ?? 0,
        "sensorData": [
          {
            "kei": "0",
            "timestamp": DateTime.now().toIso8601String(),
            "userId": user?.id??0,
            "value": pm ?? '0',
          },
          {
            "kei": "1",
            "timestamp": DateTime.now().toIso8601String(),
            "userId": user?.id??0,
            "value": hum ?? '0',
          },
          {
            "kei": "2",
            "timestamp": DateTime.now().toIso8601String(),
            "userId": user?.id??0,
            "value": temp ?? '0',
          }
        ]
      };

      if (route != null && route.routeID != null) {
        body["routeId"] = route.routeID;
      }

      final response = await http.post(
        Uri.parse(_baseUrl + '/positions/create-with-sensor-data'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Token Invalid');
      } else if (response.statusCode == 403) {
        throw Exception('Forbidden: ${response.body}');
      } else {
        throw Exception(
            'Failed to save data on server: ${response.statusCode}');
      }
    } on SocketException catch (e) {
      print('Network error: $e');
      // Save data locally if network request fails
      await DataSave().saveData(lat, lng, altitude, pm, temp, hum);
      return false;
    } on Exception catch (e) {
      print('Error saving data: $e');
      // Handle other exceptions
      return false;
    }
  }

  // Method to sync data when the connection is restored
  // Method to sync data when the connection is restored
  Future<void> syncData() async {
    try {
      // Ensure token is available
      await _ensureToken();

      // Retrieve unsynced data from local storage
      List<UserData> unsyncedData = await DataProvider.readTable();

      // Iterate through unsynced data and attempt to save to server
      for (var data in unsyncedData) {
        bool success = await saveDataToAPI(
          lat: data.latitude,
          lng: data.longitude,
          altitude: data.altitude,
          pm: data.pm,
          temp: data.temperature,
          hum: data.humidity,
        );
        if (success) {
          print('finished upoading');
          // If data sync succeeds, delete it from local storage
          await DataProvider.deleteData(data);
        } else {
          // If sync fails due to network error or other issues, log and continue
          print('Failed to sync data for ${data.time}: ${data.toString()}');
        }
      }
    } catch (e) {
      // Handle any exceptions thrown during synchronization
      print('Error syncing data: $e');
    }
  }
}
