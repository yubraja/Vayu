import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shimmer/shimmer.dart';
import 'package:vayu/core/models/pollution_data.dart';
import 'package:vayu/features/air_quality/data/map_sensor_repository.dart';
import 'package:vayu/shared/services/notification_service.dart';
import 'package:vayu/shared/widgets/app_toast.dart';
import 'package:vayu/shared/utils/aqi_utils.dart';

double? pm = null;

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

Future<Position> getCurrentLocation() async {
  try {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition();
  } catch (e) {
    print("Error getting current location: $e");
    CustomToast.showErrorMsg(
        'Error getting current location. Please try again.');

    return Position(
        longitude: 0.0,
        latitude: 0,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0);
  }
}

void fetchPollutionData(Position position) async {
  try {
    MapSensorData mapSensorData = MapSensorData();

    PollutionData? pollutionData =
        await mapSensorData.fetchDataValuesWithinRadius(
      position.latitude,
      position.longitude,
      25,
      number: 1,
    );

    if (pollutionData == null) {
      pollutionData = PollutionData(latitude: 0, longitude: 0, value: 0);
    }

    print('Current Pollution Data Value: ${pollutionData.value}');
    print('Previous PM Value: $pm');

    var currentQuality = QualityDefine(pollutionData.value);
    var previousQuality = QualityDefine(pm ?? 0);

    print('Current Quality: ${currentQuality.keys.first}');
    print('Previous Quality: ${previousQuality.keys.first}');

    if (currentQuality.keys.first != previousQuality.keys.first ) {
      String title = currentQuality.keys.first;
      String body = getQualitySuggestion(pollutionData.value);

      NotificationServices.sendInstantNotification(
        title: 'Air Quality Looks ' + title,
        body: body,
        payload: "Hey",
      );

      print('Notification Sent: $title - $body');
    } else {
      print('No significant change in pollution level.');
    }

    pm = pollutionData.value;
  } catch (e) {
    print('Error fetching pollution data: $e');
  }
}




Widget buildShimmerLoader( int val) {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
    ),
    itemCount: val, // Assuming 4 skeleton loaders
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    },
  );
}
