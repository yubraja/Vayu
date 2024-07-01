class FavoriteLocations {
  final String locationName;
  final double lat;
  final double lng;

  FavoriteLocations(
      {required this.locationName, required this.lat, required this.lng});

  Map<String, dynamic> toJson() {
    return {
      'location_name': locationName,
      'lat': lat,
      'lng': lng,
    };
  }

  factory FavoriteLocations.fromJson(Map<String, dynamic> json) {
    return FavoriteLocations(
      locationName: json['location_name'],
      lat: json['lat'],
      lng: json['lng'],
    );
  }
}
