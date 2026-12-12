// Smoke tests for the Vayu app shell.
//
// These only touch pure logic / simple widgets, so they run without a device,
// Bluetooth stack or network connection.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vayu/shared/utils/aqi_utils.dart';
import 'package:vayu/core/theme/app_colors.dart';

void main() {
  group('AQI banding', () {
    test('good air is reported as Good', () {
      expect(QualityDefine(8).keys.first, 'Good');
    });

    test('moderate air is reported as Moderate', () {
      expect(QualityDefine(20).keys.first, 'Moderate');
    });

    test('extremely high values are Hazardous', () {
      expect(QualityDefine(400).keys.first, 'Hazardous');
    });

    test('unknown values fall back to grey', () {
      expect(getColorForPollutionIndex(0), const Color.fromARGB(60, 255, 255, 255));
    });

    test('every band returns a suggestion', () {
      for (final v in [0.0, 5.0, 20.0, 45.0, 90.0, 200.0, 500.0]) {
        expect(getQualitySuggestion(v), isNotEmpty);
      }
    });
  });

  testWidgets('brand colours are stable', (tester) async {
    expect(kPrimaryColor, const Color(0xFF6F35A5));
    expect(kPrimaryLightColor, const Color(0xFFF1E6FF));
  });
}
