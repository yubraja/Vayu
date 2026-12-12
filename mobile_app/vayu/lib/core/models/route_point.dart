class Routes{



  String routeID;
  double initialLat;
  double initialLng;
  double finishLat;
  double finishLng;



  Routes({
    required this.routeID,
    required this.initialLat,
    required this.initialLng,
    required this.finishLat,
    required this.finishLng,
  });

  factory Routes.fromJson(Map<String, dynamic> json) {
    return Routes(
      routeID: json['route_id'],
      initialLat: json['initial_lat'],
      initialLng: json['initial_lng'],
      finishLat: json['finish_lat'],
      finishLng: json['finish_lng'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'route_id': routeID,
      'initial_lat': initialLat,
      'initial_lng': initialLng,
      'finish_lat': finishLat,
      'finish_lng': finishLng,
    };
  }
  



}