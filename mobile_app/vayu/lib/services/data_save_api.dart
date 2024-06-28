import 'dart:convert';

import 'package:latlong2/latlong.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/routes.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:http/http.dart' as http;

class DataSaveApi {
  final String _baseUrl = ApiConstants.baseUrl;

  Future<bool> createRoute(String startPlace, String finishPlace,
      String description, LatLng startLoc, LatLng finishLoc) async {
    try {
      print('Remotely fetching user from server');
      String? token = await TokenStorage.getAccessToken();
      print('Token: $token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse(_baseUrl + '/routes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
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
        // If the server returns an OK response, then parse the JSON.
        final jsonDecoded = jsonDecode(response.body);
        final _id = jsonDecoded['_id'];
        print('ID is here: $_id');

        await TokenStorage.saveRouteID(_id, startLoc.latitude,
            startLoc.longitude, finishLoc.latitude, finishLoc.longitude);

        return true;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
        throw Exception('Unauthorized: Token Invalid');
      } else {
        print('Failed to create route: ${response.statusCode}');
        throw Exception('Failed to create route on server');
      }
    } catch (e) {
      print('Error creating route: $e');
      throw e; // Rethrow the exception to propagate it further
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
      print('Remotely fetching user from server');
      String? token = await TokenStorage.getAccessToken();
      print('Token: $token');

      Routes? route = await TokenStorage.getRouteID();

      if (token == null) {
        throw Exception('No token found');
      }


      final response = await http.post(
        Uri.parse(_baseUrl + '/positions/create-with-sensor-data'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(
          
         {
          "lati": lat??null,
          "lngi": lng??null,
          "alti": altitude??null,
          "routeId":route==null? route!.routeID:null,
          "sensorData": [
            {
              "kei": "00",
              "timestamp": DateTime.now().toIso8601String(),
              "value": pm??null
            },
            {
              "kei": "01",
              "timestamp": DateTime.now().toIso8601String(),
              "value": temp??null
            },
            {
              "kei":"10",
              "timestamp": DateTime.now().toIso8601String(),
              "value": hum??null
            }
          ]
        }
        
        ),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // If the server returns an OK response, then parse the JSON.
        final jsonDecoded = jsonDecode(response.body);
        print('ID is here: $jsonDecoded');

       

        return true;
      } else if (response.statusCode == 401) {
        CustomToast.showErrorMsg('Unauthorized: Token Invalid');
        
        throw Exception('Unauthorized: Token Invalid');
      } else {
        print('Failed to create route: ${response.statusCode}');
        throw Exception('Failed to create route on server');
      }
    } catch (e) {
      print('Error creating route: $e');
      throw e; // Rethrow the exception to propagate it further
    }
  }






}
