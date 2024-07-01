import 'package:geocoding/geocoding.dart';

Future<String> getPlaceName(double lat, double lng) async {
  
  List<Placemark> placemarks =
      await placemarkFromCoordinates(lat, lng);
  Placemark place = placemarks[0];
return  '${place.locality}';
}
