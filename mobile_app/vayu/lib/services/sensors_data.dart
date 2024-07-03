import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:vayu/services/data_save.dart';

class SensorDataFetcher {
  final String apiUrl = 'http://159.65.157.137/sensorDatas/list/filter';
  static const double earthRadius = 6371.0; // Earth's radius in kilometers

  Future<Map<String, dynamic>> fetchDataValuesWithinRadius(
      double latitude, double longitude, double radiusInMeters) async {
    // Calculate bounding box coordinates based on radius
    Map<String, double> boundingBox =
        _calculateBoundingBox(latitude, longitude, radiusInMeters);

    // Constructing the URL with dynamic bounding box parameters
    final url = Uri.parse(
        '$apiUrl?page=1&limit=10&sortBy=createdAt&sortOrder=desc&'
        'filters=position.lngi=gt_${boundingBox['minLng']}_and_position.lngi=lt_${boundingBox['maxLng']}_and_position.lati=gt_${boundingBox['minLat']}_and_position.lati=lt_${boundingBox['maxLat']}'
        '&attributes=value,position.lngi,position.lati,aqi&'
        'conditions=aqi=not_null');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        print(data);
        return extractSensorValues(data);
      } else {
        throw Exception('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
      throw e;
    }
  }

  Map<String, double> _calculateBoundingBox(
      double lat, double lng, double radiusInMeters) {
    // Convert radius from meters to kilometers
    double radiusInKm = radiusInMeters / 1000.0;

    // Calculate deltas for latitude and longitude
    double latDelta = radiusInKm / earthRadius * (180.0 / pi);
    double lngDelta =
        radiusInKm / (earthRadius * (pi / 180.0) * cos(lat * (pi / 180.0)));

    // Calculate bounding box coordinates
    double minLat = lat - latDelta;
    double maxLat = lat + latDelta;
    double minLng = lng - lngDelta;
    double maxLng = lng + lngDelta;

    return {
      'minLat': minLat,
      'maxLat': maxLat,
      'minLng': minLng,
      'maxLng': maxLng,
    };
  }

  Map<String, double> extractSensorValues(List<dynamic> data) {
    double pm = 0.0;
    double temperatureValue = 0.0;
    double humidityValue = 0.0;

    int count = 0; // Counter to limit to 10 data points with 'aqi' parameter

    for (var item in data) {
      if (item.containsKey('kei') && item.containsKey('value')) {
        var kei = item['kei'];
        var value = item['value'];

        switch (kei) {
          case '0':
            pm = value.toDouble();
            break;
          case '1':
            temperatureValue = value.toDouble();
            break;
          case '2':
            humidityValue = value.toDouble();
            break;
          default:
            // Handle other keys if needed
            break;
        }
      }

      // Limit to 10 data points with 'aqi' parameter
      if (item.containsKey('aqi')) {
        count++;
        if (count >= 10) {
          break;
        }
      }
    }

    return {
      'pressure': pm, // Default to 0.0 if value not found
      'temperature': temperatureValue,
      'humidity': humidityValue,
    };
  }

  Future<List<PollutionData>> getPollutionDataWithinBounds(
      double northLat, double westLng, double southLat, double eastLng) async {
    final url = Uri.parse(
        '$apiUrl?page=1&limit=10&sortBy=createdAt&sortOrder=desc&'
        'filters=position.lati=gt_${southLat}_and_position.lati=lt_${northLat}_and_position.lngi=gt_${westLng}_and_position.lngi=lt_${eastLng}'
        '&attributes=value,position.lngi,position.lati,kei&'
        'conditions=kei=0');

    int retries = 3;
    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = json.decode(response.body)['data'];
          print(data);
          return data
              .where((item) => item['kei'] == '0')
              .map<PollutionData>((item) => PollutionData.fromJson(item))
              .toList();
        } else {
          throw HttpException('Failed to fetch data: ${response.statusCode}');
        }
      } catch (e) {
        if (attempt == retries - 1) {
          print('Error fetching data after $retries attempts: $e');
          throw e;
        } else {
          print('Retrying... (${attempt + 1}/$retries)');
          await Future.delayed(Duration(seconds: 2));
        }
      }
    }
    return [];
  }
}
