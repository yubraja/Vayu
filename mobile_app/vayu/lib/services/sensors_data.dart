import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class SensorDataFetcher {
  final String apiUrl = 'http://159.65.157.137/sensorDatas/list/filter';
  static const double earthRadius = 6371.0; // Earth's radius in kilometers

  Future<Map<String, dynamic>> fetchDataValuesWithinRadius(
      double latitude, double longitude, double radiusInMeters) async {
    Map<String, dynamic> boundingBox =
        _calculateBoundingBox(latitude, longitude, radiusInMeters);

    // Fetch data for each kei value
    List<dynamic> pmData = await _fetchDataForKei(boundingBox, "0");
    List<dynamic> humidityData = await _fetchDataForKei(boundingBox, "1");
        List<dynamic> temperatureData = await _fetchDataForKei(boundingBox, "2");


    return _extractAndCalculateAverages(pmData, temperatureData, humidityData);
  }

  Future<List<dynamic>> _fetchDataForKei(
      Map<String, dynamic> boundingBox, String kei) async {
    final url = Uri.parse(
      '$apiUrl?page=1&limit=3&sortBy=timestamp&sortOrder=desc&filters=kei=eq_$kei&filters=position.lati=gt_${boundingBox['minLat']}&filters=position.lati=lt_${boundingBox['maxLat']}&filters=position.lngi=gt_${boundingBox['minLng']}&filters=position.lngi=lt_${boundingBox['maxLng']}',
    );

    print('API URL: $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        print('API Response Data for kei=$kei: $data');

        return data;
      } else {
        throw Exception('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data for kei=$kei: $e');
      return [];
    }
  }

  Map<String, dynamic> _calculateBoundingBox(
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

  Map<String, dynamic> _extractAndCalculateAverages(List<dynamic> pmData,
      List<dynamic> temperatureData, List<dynamic> humidityData) {
    double pmSum = 0.0;
    double temperatureSum = 0.0;
    double humiditySum = 0.0;
    int pmCount = pmData.length;
    int temperatureCount = temperatureData.length;
    int humidityCount = humidityData.length;
    String? timeStamp;

    // Calculate sum for PM data
    for (var item in pmData) {
      double value = (item['value'] ?? 0).toDouble();
      pmSum += value;
      if (timeStamp == null) {
        timeStamp = item['timestamp'];
      }
    }

    // Calculate sum for Temperature data
    for (var item in temperatureData) {
      double value = (item['value'] ?? 0).toDouble();
      temperatureSum += value;
      if (timeStamp == null) {
        timeStamp = item['timestamp'];
      }
    }

    // Calculate sum for Humidity data
    for (var item in humidityData) {
      double value = (item['value'] ?? 0).toDouble();
      humiditySum += value;
      if (timeStamp == null) {
        timeStamp = item['timestamp'];
      }
    }

    // Calculate averages
    double pmAverage = pmCount > 0 ? pmSum / pmCount : 0.0;
    double temperatureAverage =
        temperatureCount > 0 ? temperatureSum / temperatureCount : 0.0;
    double humidityAverage =
        humidityCount > 0 ? humiditySum / humidityCount : 0.0;

    return {
      'pmvalue': double.parse(pmAverage.toStringAsFixed(2)),
      'temperature': double.parse(temperatureAverage.toStringAsFixed(2)),
      'humidity': double.parse(humidityAverage.toStringAsFixed(2)),
      'timestamp': timeStamp ?? DateTime.now().toIso8601String(),
    };
  }
}
