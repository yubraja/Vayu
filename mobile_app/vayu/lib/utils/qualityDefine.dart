import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/config/constant.dart';
import 'package:vayu/models/pollution_data.dart';
import 'package:vayu/services/data_save.dart';
import 'package:vayu/utils/functions.dart';

String temperature(double temp) {
  if (temp < -20) {
    return 'Extreme Cold';
  } else if (temp < -10) {
    return 'Very Cold';
  } else if (temp < 0) {
    return 'Cold';
  } else if (temp < 10) {
    return 'Cool';
  } else if (temp < 20) {
    return 'Brisk';
  } else if (temp < 30) {
    return 'Warm';
  } else if (temp < 35) {
    return 'Hot';
  } else if (temp < 40) {
    return 'Very Hot';
  }
  return 'Extreme Hot';
}

Map<String, Color> QualityDefine(double value) {
  if (value <= 0) {
    return {
      "Unknwon": backgroundColor,
    };
  } else if (value <= 12) {
    return {
      "Good": Color.fromARGB(255, 2, 126, 6),
    };
  } else if (value <= 35.4) {
    return {
      "Moderate": Color.fromARGB(255, 135, 129, 70),
    };
  } else if (value <= 55.4) {
    return {
      "Unhealthy ": Colors.orange,
    };
  } else if (value <= 150.4) {
    return {
      "V. Unhealthy": Colors.red,
    };
  } else if (value <= 250.4) {
    return {
      "V. Unhealthy": Colors.purple,
    };
  }
  return {
    'Hazardous': Color.fromARGB(255, 128, 0, 0),
  };
}

Color getColorForPollutionIndex(double index) {
  if (index <= 0) {
    return const Color.fromARGB(60, 255, 255, 255);
  } else if (index < 12) {
    return Colors.green; // Good
  } else if (index < 35.4) {
    return Colors.yellow; // Moderate
  } else if (index < 55.4) {
    return Colors.orange; // Unhealthy for Sensitive Groups
  } else if (index < 150.4) {
    return Colors.red; // Unhealthy
  } else if (index < 250.4) {
    return Colors.purple; // Very Unhealthy
  } else {
    return Color.fromARGB(255, 128, 0, 0); // Hazardous
  }
}

String getQualitySuggestion(double value) {
  if (value <= 0) {
    return "Check your sensor or data source.";
  } else if (value <= 12) {
    return "Enjoy your outdoor activities!";
  } else if (value <= 35.4) {
    return "Sensitive individuals should reduce prolonged outdoor exertion.";
  } else if (value <= 55.4) {
    return "People with respiratory issues should limit outdoor activities.";
  } else if (value <= 150.4) {
    return "Everyone should reduce prolonged outdoor exertion.";
  } else if (value <= 250.4) {
    return "Wear a mask and avoid outdoor activities.";
  }
  return "Avoid outdoor activities and stay indoors.";
}

List<CircleMarker> buildPollutionCircles(List<PollutionData?> pollutionData) {
  List<CircleMarker> circles = [];

  for (var entry in pollutionData) {
    if (entry != null) {
      circles.add(CircleMarker(
          point: LatLng(entry.latitude, entry.longitude),
          radius: 50,
          color: getColorForPollutionIndex(entry.value).withOpacity(0.2)));
    }
  }

  return circles;
}

List<Marker> buildPollutionMarkers(List<PollutionData?> pollutionData) {
  List<Marker> marker = [];

  for (var entry in pollutionData) {
    if (entry != null) {
      marker.add(
        Marker(
            point: LatLng(entry.latitude, entry.longitude),
            child: Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Text(
                  //   entry.value.toStringAsFixed(2),
                  //   style: TextStyle(
                  //     fontSize: 12,
                  //     color: Colors.white,
                  //     fontWeight: FontWeight.bold,
                  //   ),
                  // ),
                ],
              ),
            )),
      );
    }
  }
  return marker;
}

Future<bool> showAddFavoriteDialog(
    {String? searchLocationName,
    required double initialLat,
    required double initialLng,
    required BuildContext context}) async {
  String searchLocation = searchLocationName != null
      ? searchLocationName
      : await getAddressFromLatLng(
          initialLat,
          initialLng,
        );

  return await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Add to Favorites'),
            content: Text('Do you want to add $searchLocation to favorites?'),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
              ),
              TextButton(
                child: Text('Yes'),
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          );
        },
      ) ??
      false;
}

Future<String> getAddressFromLatLng(double lat, double long) async {
  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat, long);
    if (placemarks.isNotEmpty) {
      Placemark place = placemarks[0];

      return getAddress(place);
    }
    return '';
  } catch (e) {
    debugPrint(e.toString());
    return '';
  }
}

Future<void> checkGps(context) async {
  if (!(await Geolocator.isLocationServiceEnabled())) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Can't get current location"),
          content: const Text('Please make sure you enable GPS and try again'),
          actions: <Widget>[
            TextButton(
              child: const Text('Ok'),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
