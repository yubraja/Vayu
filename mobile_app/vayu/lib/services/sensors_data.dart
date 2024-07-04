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
    Map<String, double> boundingBox =
        _calculateBoundingBox(latitude, longitude, radiusInMeters);

    final url = Uri.parse(
      '$apiUrl?page=1&limit=10&sortBy=createdAt&sortOrder=desc&filters=position.lati=gt_${boundingBox['minLat']}&filters=position.lati=lt_${boundingBox['maxLat']}&attributes=value,kei&filters=position.lngi=gt_${boundingBox['minLng']}&filters=position.lngi=lt_${boundingBox['maxLng']}',
    );

    //http: //159.65.157.137/sensorDatas/list/filter?page=1&limit=10&sortBy=createdAt&sortOrder=desc&filters=position.lati=gt_27.68568447839408_and_position.lati=lt_27.687483121605915&
    //attributes=value,kei&filters=position.lngi=gt_83.43124779399177_and_position.lngi=lt_83.43327900600822

    print('API URL: $url');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        print('API Response Data: $data');

        return extractAndCalculateAverages(data);
      } else {
        throw Exception('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
      return {
        'pmvalue': 0.0,
        'temperature': 0.0,
        'humidity': 0.0,
      };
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

  Map<String, double> extractAndCalculateAverages(List<dynamic> data) {
    if (data.isEmpty) {
      print('No data available within the bounding box.');
      return {
        'pmvalue': 0.0,
        'temperature': 0.0,
        'humidity': 0.0,
      };
    }

    double pmSum = 0.0;
    double temperatureSum = 0.0;
    double humiditySum = 0.0;
    int pmCount = 0;
    int temperatureCount = 0;
    int humidityCount = 0;

    data.forEach((item) {
      print('Raw Data Item: $item');

      double lati = item['position']['lati'] ?? 0.0;
      double lngi = item['position']['lngi'] ?? 0.0;
      double value =
          (item['value'] ?? 0).toDouble(); // Ensure value is a double

      print('Data Point: Lat=$lati, Lng=$lngi, Value=$value');

      if (item.containsKey('kei') && item.containsKey('value')) {
        var kei = item['kei'];
        print('Kei: $kei, Value: $value');

        switch (kei) {
          case "0":
            pmSum += value;

            pmCount++;
            print('Updated PM Sum: $pmSum, PM Count: $pmCount');
            break;
          case "1":
            temperatureSum += value;
            temperatureCount++;
            print(
                'Updated Temperature Sum: $temperatureSum, Temperature Count: $temperatureCount');
            break;
          case "2":
            humiditySum += value;
            humidityCount++;
            print(
                'Updated Humidity Sum: $humiditySum, Humidity Count: $humidityCount');
            break;
          default:
            // Handle other kei values here if needed
            print('Ignoring unrecognized kei: $kei');
            break;
        }
      } else {
        print('Kei or value not found in item');
      }
    });

    print('Final PM Sum: $pmSum, Final PM Count: $pmCount');
    print(
        'Final Temperature Sum: $temperatureSum, Final Temperature Count: $temperatureCount');
    print(
        'Final Humidity Sum: $humiditySum, Final Humidity Count: $humidityCount');

    double pmAverage = pmCount > 0 ? pmSum / pmCount : 0.0;
    double temperatureAverage =
        temperatureCount > 0 ? temperatureSum / temperatureCount : 0.0;
    double humidityAverage =
        humidityCount > 0 ? humiditySum / humidityCount : 0.0;

    print(pmAverage);
    print('final updated');

    return {
      'pmvalue': double.parse(pmAverage.toStringAsFixed(2)),
      'temperature': double.parse(temperatureAverage.toStringAsFixed(2)),
      'humidity': double.parse(humidityAverage.toStringAsFixed(2)),
    };
  }

  Future<List<PollutionData>> getPollutionDataWithinBounds(
      double northLat, double westLng, double southLat, double eastLng) async {
    try {
      final url = Uri.parse(
        '$apiUrl?page=1&limit=10&sortBy=createdAt&sortOrder=desc'
        '&filters=position.lati=gt_${southLat}&filters=position.lati=lt_${northLat}'
        '&filters=position.lngi=gt_${westLng}&filters=position.lngi=lt_${eastLng}'
        '&filters=kei=eq_0'
        '&attributes=value,kei',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body)['data'];

        List<PollutionData> pollutionDataList = [];

        for (var item in jsonData) {
          if (item.containsKey('kei') && item.containsKey('value')) {
            var kei = item['kei'];
            var value = item['value'];

            if (kei == '0') {
              PollutionData pollutionData = PollutionData(
                latitude: item['position']['lati'],
                longitude: item['position']['lngi'],
                value: double.parse(value.toString()),
              );
              pollutionDataList.add(pollutionData);
            }
          }
        }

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
