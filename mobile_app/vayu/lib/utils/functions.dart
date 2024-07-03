import 'package:geocoding/geocoding.dart';


String getAddress(Placemark place) {
  print(place.locality);
  print(place.administrativeArea);
  print(place.street);
  print(place.country);
  print(place.subLocality);

  if (place.street != null && !place.street!.contains('+')) {
    return place.street ?? 'Unknown';
  } else if (place.subLocality != null && !place.subLocality!.contains('+')) {
    return place.subLocality ?? 'Unknown';
  } else if (place.locality != null && !place.locality!.contains('+')) {
    return place.locality ?? 'Unknown';
  } else if (place.subAdministrativeArea != null &&
      !place.subAdministrativeArea!.contains('+')) {
    return place.subAdministrativeArea ?? 'Unknown';
  } else if (place.administrativeArea != null &&
      !place.administrativeArea!.contains('+')) {
    return place.administrativeArea ?? 'Unknown';
  } else {
    return place.country ?? "Unknown";
  }

}
