import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:vayu/core/config/api_config.dart';
import 'package:vayu/core/models/pollution_data.dart';
import 'package:vayu/features/air_quality/data/local_repository.dart';

class MapSensorData {
  final String apiUrl = '${ApiConfig.baseUrl}/sensorDatas/list/filter';
  static const double earthRadius = 6371.0; // Earth's radius in kilometers

  Future<PollutionData?> fetchDataValuesWithinRadius(
      double latitude, double longitude, double radiusInMeters,
      {int number=3}) async {
    Map<String, double> boundingBox =
        _calculateBoundingBox(latitude, longitude, radiusInMeters);

    final url = Uri.parse(
      '$apiUrl?page=1&limit=1&sortBy=timestamp&sortOrder=desc&filters=position.lati=gt_${boundingBox['minLat']}&filters=position.lati=lt_${boundingBox['maxLat']}&attributes=value,kei&filters=position.lngi=gt_${boundingBox['minLng']}&filters=position.lngi=lt_${boundingBox['maxLng']}&filters=kei=eq_0',
    );


    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        return extractAndCalculateAverages(data, latitude, longitude) ?? null;
      } else {
        throw Exception('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      return null;
    }
  }

  Map<String, double> _calculateBoundingBox(
      double lat, double lng, double radiusInMeters) {
    // Convert radius to kilometers
    double radiusInKm = radiusInMeters / 1000.0;

    // Calculate latitude delta in degrees
    double latDelta = radiusInKm / earthRadius * (180.0 / pi);

    // Calculate longitude delta in degrees
    double lngDelta =
        radiusInKm / (earthRadius * cos(lat * (pi / 180.0))) * (180.0 / pi);

    // Calculate bounding box coordinates
    double minLat = lat - latDelta;
    double maxLat = lat + latDelta;
    double minLng = lng - lngDelta;
    double maxLng = lng + lngDelta;

    // Return the bounding box coordinates as a map
    return {
      'minLat': minLat,
      'maxLat': maxLat,
      'minLng': minLng,
      'maxLng': maxLng,
    };
  }

  PollutionData? extractAndCalculateAverages(
      List<dynamic> data, double latitude, double longitude) {
    if (data.isEmpty) {
      return null;
    }

    double pmSum = 0.0;

    int pmCount = 0;

    data.forEach((item) {

      double lati = item['position']['lati'] ?? 0.0;
      double lngi = item['position']['lngi'] ?? 0.0;
      double value =
          (item['value'] ?? 0).toDouble(); // Ensure value is a double


      if (item.containsKey('kei') && item.containsKey('value')) {
        var kei = item['kei'];

        switch (kei) {
          case "0":
            pmSum += value;

            pmCount++;
            break;

          default:
            // Handle other kei values here if needed
            break;
        }
      } else {
      }
    });


    double pmAverage = pmCount > 0 ? pmSum / pmCount : 0.0;


    return PollutionData(
        latitude: latitude, longitude: longitude, value: pmAverage);
  }
}
