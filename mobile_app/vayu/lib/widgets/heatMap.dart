import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class HeatmapLayer extends StatelessWidget {
  final List<Heatmap> heatmap;

  HeatmapLayer({
    required this.heatmap,
  });

  @override
  Widget build(BuildContext context) {
    return _HeatmapLayer(heatmap: heatmap);
  }
}

class _HeatmapLayer extends StatelessWidget {
  final List<Heatmap> heatmap;

  const _HeatmapLayer({Key? key, required this.heatmap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return CustomPaint(
          painter: _HeatmapPainter(heatmap),
          size: Size(constraints.maxWidth, constraints.maxHeight),
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  final List<Heatmap> heatmap;

  _HeatmapPainter(this.heatmap);

  @override
  void paint(Canvas canvas, Size size) {
    for (final heatmapData in heatmap) {
      final points = heatmapData.points;
      final radius = heatmapData.radius;
      final color = heatmapData.color;

      final paint = Paint()..color = color.withOpacity(0.6);

      for (final point in points) {
        final pixelPoint = pointToPixel(point, size);

        canvas.drawCircle(
          pixelPoint,
          radius,
          paint,
        );
      }
    }
  }

  Offset pointToPixel(LatLng point, Size size) {
    // Here you should implement the logic to convert LatLng points to pixel points based on the map view size
    // You can use the FlutterMap's mapState or other methods to achieve this conversion
    // For simplicity, let's assume a direct conversion without considering the map view state
    return Offset(point.longitude, point.latitude);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class Heatmap {
  final List<LatLng> points;
  final double radius;
  final Color color;

  Heatmap({
    required this.points,
    required this.radius,
    required this.color,
  });
}
