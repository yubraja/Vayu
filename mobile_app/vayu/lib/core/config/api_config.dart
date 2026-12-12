/// Backend endpoints used by the repositories under `features/*/data`.
///
/// Override at build time with:
///   flutter run --dart-define=VAYU_API_URL=https://staging.example.com
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'VAYU_API_URL',
    defaultValue: 'https://bitglobalservice.com',
  );

  static Uri sensorFilter() => Uri.parse('$baseUrl/sensorDatas/list/filter');
}
