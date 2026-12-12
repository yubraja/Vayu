class PollutionData {
  final double latitude;
  final double longitude;
  final double value;

  PollutionData(
      {required this.latitude, required this.longitude, required this.value});

  factory PollutionData.fromJson(Map<String, dynamic> json) {
    return PollutionData(
      latitude: json['position']['lati'],
      longitude: json['position']['lngi'],
      value: json['value'] != null ? json['value'].toDouble() : 0.0,
    );
  }
}
