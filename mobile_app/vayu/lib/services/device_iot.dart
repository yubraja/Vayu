import 'dart:convert';
import 'package:http/http.dart' as http;

class DeviceIot {
  final String apiUrl = 'http://159.65.157.137/sensorDatas/list/filter';

  Future<Map<String, dynamic>> fetchDataIot(String deviceId) async {
    // final url = Uri.parse(
    //   '$apiUrl?page=1&limit=1&sortBy=createdAt&sortOrder=desc&filters=device._id=eq_$deviceId&attributes=value,kei',
    // );

    final url = Uri.parse(
      '$apiUrl?page=1&limit=1&sortBy=createdAt&sortOrder=desc&filters=device._id=eq_6684401c1aef92c4979ee0f9attributes=value,kei',
    );

    try {
      final response = await http.get(url);
      print('hey');
      print('badar');
      print('ddo'); 
      print(response);

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        print('API Response Data: $data');

        double pmValue = 0.0;
        double temperature = 0.0;
        double humidity = 0.0;

        if (data.isNotEmpty) {
          for (var item in data) {
            if (item['kei'] == 'pmvalue') {
              pmValue = item['value'].toDouble();
            } else if (item['kei'] == 'temperature') {
              temperature = item['value'].toDouble();
            } else if (item['kei'] == 'humidity') {
              humidity = item['value'].toDouble();
            }
          }
        }

        return {
          'pmvalue': pmValue,
          'temperature': temperature,
          'humidity': humidity,
        };
      } else {
        print('Failed to load data: ${response.statusCode}');
        return {
          'pmvalue': 0.0,
          'temperature': 0.0,
          'humidity': 0.0,
        };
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
}
