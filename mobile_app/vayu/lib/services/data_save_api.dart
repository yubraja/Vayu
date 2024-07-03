import 'dart:convert';
import 'package:latlong2/latlong.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/routes.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:http/http.dart' as http;

class DataSaveApi {
  // Base URL for API
  final String _baseUrl = ApiConstants.baseUrl;
  // Singleton instance
  static final DataSaveApi _instance = DataSaveApi._internal();
  // Access token
  String? _token;

  // Private constructor
  DataSaveApi._internal();

  // Factory constructor
  factory DataSaveApi() {
    return _instance;
  }

  // Method to get the token, ensuring it is only fetched once
  Future<void> _ensureToken() async {
    if (_token == null) {
      _token = await TokenStorage.getAccessToken();
      print('Fetched Token: $_token');
    }
  }

  // Method to create a route
  Future<bool> createRoute(String startPlace, String finishPlace,
      String description, LatLng startLoc, LatLng finishLoc) async {
    try {
      print('Remotely fetching user from server');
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

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final jsonDecoded = jsonDecode(response.body);
        final _id = jsonDecoded['_id'];
        print('ID is here: $_id');

        await TokenStorage.saveRouteID(_id, startLoc.latitude,
            startLoc.longitude, finishLoc.latitude, finishLoc.longitude);

        return true;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
        throw Exception('Unauthorized: Token Invalid');
      } else if (response.statusCode == 403) {
        print('Forbidden: ${response.body}');
        throw Exception('Forbidden: ${response.body}');
      } else {
        print('Failed to create route: ${response.statusCode}');
        throw Exception('Failed to create route on server');
      }
    } catch (e) {
      print('Error creating route: $e');
      throw e; // Rethrow the exception to propagate it further
    }
  }

  // Method to save data to API
  Future<bool> saveDataToAPI({
    double? lat,
    double? lng,
    double? altitude,
    String? pm,
    String? temp,
    String? hum,
  }) async {
    try {
      print('Remotely fetching user from server');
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
            "userId": 1,
            "value": pm ?? '0',
          },
          {
            "kei": "1",
            "timestamp": DateTime.now().toIso8601String(),
            "userId": 1,
            "value": temp ?? '0',
          },
          {
            "kei": "2",
            "timestamp": DateTime.now().toIso8601String(),
            "userId": 1,
            "value": hum ?? '0',
          }
        ]
      };

      if (route != null) {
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

      print('Request Body: ${jsonEncode(body)}');
      print('Request Headers: ${response.request?.headers}');
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final jsonDecoded = jsonDecode(response.body);
        print('ID is here: $jsonDecoded');
        return true;
      } else if (response.statusCode == 401) {
        print('Unauthorized: Token Invalid');
        throw Exception('Unauthorized: Token Invalid');
      } else if (response.statusCode == 403) {
        print('Forbidden: ${response.body}');
        throw Exception('Forbidden: ${response.body}');
      } else {
        print('Failed to create route: ${response.statusCode}');
        throw Exception('Failed to create route on server');
      }
    } catch (e) {
      print('Error creating route: $e');
      throw e;
    }
  }
}
