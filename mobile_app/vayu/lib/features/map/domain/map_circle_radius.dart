import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapCircleRadiusCalculator {
  static const double earthCircumference =
      40075017; // Earth's circumference in meters

  double calculateRadius(double zoomLevel, double mapWidth, double mapHeight) {
    // Calculate the visible distance (in meters) at the current zoom level
    double visibleDistance = _calculateVisibleDistance(zoomLevel, mapWidth);

    // Determine the number of rows and columns for 12 circles
    int numCols = 4;

    // Calculate the radius so that the circles fit within the map dimensions
    double circleDiameter = visibleDistance / numCols;
    double radius = circleDiameter / 2;

    print(radius);

    return radius;
  }

  double _calculateVisibleDistance(double zoomLevel, double mapWidth) {
    // Calculate the scale based on the zoom level
    num scale = pow(2, zoomLevel);

    // Calculate the visible width of the Earth at the current zoom level
    double visibleWidth = earthCircumference / scale;

    // Calculate the visible distance in meters
    double visibleDistance = (mapWidth / 256) * visibleWidth;

    return visibleDistance;
  }

  List<LatLng> generateEquallyDistributedPoints(
      LatLngBounds bounds, double radiusInMeters, int numPoints) {
    List<LatLng> points = [];
    double angleIncrement = (2 * pi) / numPoints;

    // Calculate the center of the visible bounds
    double latCenter = (bounds.north + bounds.south) / 2;
    double lngCenter = (bounds.east + bounds.west) / 2;

    double earthRadius = 6371000;

    for (int i = 0; i < numPoints; i++) {
      double currentAngle = angleIncrement * i;

      double dx = radiusInMeters * cos(currentAngle);
      double dy = radiusInMeters * sin(currentAngle);

      double latPoint = latCenter + (180 * dy / (pi * earthRadius));
      double lngPoint = lngCenter +
          (180 * dx / (pi * earthRadius * cos(latCenter * pi / 180)));

      points.add(LatLng(latPoint, lngPoint));
    }

    return points;
  }
}
