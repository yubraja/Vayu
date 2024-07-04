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
        '$apiUrl?page=1&limit=20&sortBy=createdAt&sortOrder=desc&'
        'filters=position.lngi=gt_${boundingBox['minLng']}_and_position.lngi=lt_${boundingBox['maxLng']}_and_position.lati=gt_${boundingBox['minLat']}_and_position.lati=lt_${boundingBox['maxLat']}'
        '&attributes=value,position.lngi,position.lati,aqi&'
        'conditions=aqi=not_null');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        print(data);
        return extractAndCalculateAverages(data);
      } else {
        throw Exception('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
      // Handle the case where data fetch fails, return default values
      return {
        'pressure': 0.0,
        'temperature': 0.0,
        'humidity': 0.0,
      };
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

  Map<String, double> extractAndCalculateAverages(List<dynamic> data) {
    double pmSum = 0.0;
    double temperatureSum = 0.0;
    double humiditySum = 0.0;
    int pmCount = 0;
    int temperatureCount = 0;
    int humidityCount = 0;

    for (var item in data) {
      if (item.containsKey('kei') && item.containsKey('value')) {
        var kei = item['kei'];
        var value = item['value'];

        switch (kei) {
          case '0':
            pmSum += value.toDouble();
            pmCount++;
            break;
          case '1':
            temperatureSum += value.toDouble();
            temperatureCount++;
            break;
          case '2':
            humiditySum += value.toDouble();
            humidityCount++;
            break;
          default:
            // Handle other keys if needed
            break;
        }
      }
    }

    // Calculate averages
    double pmAverage = pmCount > 0 ? pmSum / pmCount : 0.0;
    double temperatureAverage =
        temperatureCount > 0 ? temperatureSum / temperatureCount : 0.0;
    double humidityAverage =
        humidityCount > 0 ? humiditySum / humidityCount : 0.0;

    return {
      'pressure': double.parse(pmAverage.toStringAsFixed(2)),
      'temperature': double.parse(temperatureAverage.toStringAsFixed(2)),
      'humidity': double.parse(humidityAverage.toStringAsFixed(2)),
    };
  }

  Future<List<PollutionData>> getPollutionDataWithinBounds(
      double northLat, double westLng, double southLat, double eastLng) async {
    final url = Uri.parse(
        '$apiUrl?page=1&limit=10&sortBy=createdAt&sortOrder=desc&'
        'filters=position.lati=gt_${southLat}_and_position.lati=lt_${northLat}_and_position.lngi=gt_${westLng}_and_position.lngi=lt_${eastLng}'
        '&attributes=value,kei');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body)['data'];

        // Map to store cumulative values and counts per location
        Map<String, Map<String, dynamic>> cumulativeData = {};

        for (var item in jsonData) {
          if (item.containsKey('kei') && item.containsKey('value')) {
            var kei = item['kei'];
            var value = item['value'];

            if (kei == '0') {
              String locationKey =
                  '${item['position']['lati']},${item['position']['lngi']}';

              if (!cumulativeData.containsKey(locationKey)) {
                cumulativeData[locationKey] = {
                  'sum': 0.0,
                  'count': 0,
                  'latitude': item['position']['lati'],
                  'longitude': item['position']['lngi'],
                };
              }

              cumulativeData[locationKey]!['sum'] +=
                  double.parse(value.toString());
              cumulativeData[locationKey]!['count']++;
            }
          }
        }

        // Calculate averages and create PollutionData objects
        List<PollutionData> pollutionDataList = [];
        cumulativeData.forEach((key, value) {
          double averageValue =
              value['count'] > 0 ? value['sum'] / value['count'] : 0.0;
          PollutionData pollutionData = PollutionData(
            latitude: value['latitude'],
            longitude: value['longitude'],
            value: averageValue,
          );
          pollutionDataList.add(pollutionData);
        });

        return pollutionDataList;
      } else {
        throw HttpException('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
      throw e;
    }
  }

}
