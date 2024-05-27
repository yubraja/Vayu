// lib/widgets/heatmap_painter.dart

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:vayu/utils/qualityDefine.dart';

class PollutionData {
  final LatLng location;
  final double pollutionLevel;

  PollutionData({required this.location, required this.pollutionLevel});
}

class HeatmapPainter extends CustomPainter {
final List<PollutionData> pollutionData;
  final Function(double) getColorForPollution;

  HeatmapPainter(this.pollutionData, this.getColorForPollution);

  @override
  void paint(Canvas canvas, Size size) {
    for (var data in pollutionData) {
      final paint = Paint()
        ..color = getColorForPollution(data.pollutionLevel).withOpacity(0.5)
        ..style = PaintingStyle.fill;

      final double x = data.location.longitude;
      final double y = data.location.latitude;

      // Assuming a conversion from LatLng to pixel coordinates
      final Offset offset = _latLngToOffset(data.location, size);
      canvas.drawCircle(offset, 20, paint);
    }
    }

  Offset _latLngToOffset(LatLng latLng, Size size) {
    // Convert LatLng to pixel offset
    // You will need to implement the correct conversion based on your map's projection and view
    // This is a placeholder conversion for demonstration purposes
    return Offset(
      (latLng.longitude + 180) / 360 * size.width,
      (latLng.latitude + 90) / 180 * size.height,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
