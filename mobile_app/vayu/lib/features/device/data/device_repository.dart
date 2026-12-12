import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:vayu/core/config/api_config.dart';

class DeviceIot {
  final String apiUrl = '${ApiConfig.baseUrl}/sensorDatas/list/filter';

  Future<Map<String, dynamic>> fetchDataIot(String deviceId) async {
    double pmValue = 0.0;
    double temperature = 0.0;
    double humidity = 0.0;

    try {
      // Fetch PM2.5 value (kei = "0")
      pmValue = await _fetchSingleValue(deviceId, '0');

      // Fetch Temperature value (kei = "1")
      humidity = await _fetchSingleValue(deviceId, '1');

      // Fetch Humidity value (kei = "2")
      temperature = await _fetchSingleValue(deviceId, '2');

      return {
        'pmvalue': pmValue,
        'temperature': temperature,
        'humidity': humidity,
      };
    } catch (e) {
      return {
        'pmvalue': 0.0,
        'temperature': 0.0,
        'humidity': 0.0,
      };
    }
  }

  Future<double> _fetchSingleValue(String deviceId, String kei) async {
    final url = Uri.parse(
      '$apiUrl?page=1&limit=1&sortBy=timestamp&sortOrder=desc&filters=device.serialNo=eq_$deviceId&filters=kei=eq_$kei&attributes=value,kei',

      // '$apiUrl?page=1&limit=1&sortBy=timestamp&sortOrder=desc&filters=device._id=eq_6684401c1aef92c4979ee0f9&filters=kei=eq_$kei&attributes=value,kei',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];
      if (data.isNotEmpty) {
        return data[0]['value'].toDouble();
      } else {
        return 0.0;
      }
    } else {
      return 0.0;
    }
  }
}
