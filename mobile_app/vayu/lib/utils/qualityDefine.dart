import 'package:flutter/material.dart';

Map<String, Color> QualityDefine(double value) {
  if (value < 12) {
    return {
      "Good":  Color.fromARGB(255, 5, 109, 9)
,
    };
  } else if (value < 35.4) {
    return {
      "Moderate": Color.fromARGB(255, 254, 230, 12),
    };
  } else if (value < 55.4) {
    return {
      "Unhealthy ": Colors.orange,
    };
  } else if (value < 150.4) {
    return {
      "V. Unhealthy": Colors.red,
    };
  } else if (value < 250.4) {
    return {
      "V. Unhealthy": Colors.purple,
    };
  }
  return {
    'Hazardous': Color.fromARGB(255, 128, 0, 0),
  };
}
