import 'dart:convert';
import 'package:http/http.dart' as http;

class SensorDataFetcher {
  final String apiUrl = 'http://159.65.157.137/sensorDatas/list/filter';

  Future<Map<String, dynamic>> fetchDataValuesWithinRadius(
      double latitude, double longitude) async {
    // Constructing the URL with dynamic latitude and longitude parameters
    final url = Uri.parse(
        '$apiUrl?page=1&limit=10&sortBy=createdAt&sortOrder=desc&'
        'filters=position.lngi=gt_${longitude}_and_position.lati=gt_$latitude'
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

  Map<String, dynamic> extractSensorValues(List<dynamic> data) {
    double pm = 0.0;
    double temperatureValue = 0.0;
    double humidityValue = 0.0;
    String timeLastUpdated = '';

    bool isFirstDataPoint = true; // To track the first data point

    int count = 0; // Counter to limit to 10 data points with 'aqi' parameter

    for (var item in data) {
      if (item.containsKey('kei') && item.containsKey('value')) {
        if (isFirstDataPoint) {
          timeLastUpdated = item['timestamp'];
          isFirstDataPoint = false; // Set to false after the first data point
        }

        var kei = item['kei'];
        var value = item['value'];

        switch (kei) {
          case '00':
            pm = value.toDouble();
            break;
          case '01':
            temperatureValue = value.toDouble();
            break;
          case '10':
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
      'timeLastUpdated': timeLastUpdated,
      'pressure': pm, // Default to 0.0 if value not found
      'temperature': temperatureValue,
      'humidity': humidityValue,
    };
  }
}
