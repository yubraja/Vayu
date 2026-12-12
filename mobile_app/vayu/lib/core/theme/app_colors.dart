/// Visual identity for the Vayu app.
///
/// Every screen pulls its colours from here, so re-theming the app means
/// editing this one file. Values match the palette used in the design.
import 'package:flutter/material.dart';

/// Brand purple — primary buttons, app-bar titles, active tabs.
const kPrimaryColor = Color(0xFF6F35A5);

/// Tinted background used behind text fields and soft chips.
const kPrimaryLightColor = Color(0xFFF1E6FF);

/// Success / "good air" green.
const greenColor = Color(0xFF2EA46A);

/// Default breathing room used across paddings.
const double defaultPadding = 16.0;

/// Air-quality band colours (pm2.5 breakpoints, see `shared/utils/aqi_utils.dart`).
const kAqiGood = Color(0xFF027E06);
const kAqiModerate = Color(0xFF87814A);
const kAqiSensitive = Color(0xFFFF9800);
const kAqiUnhealthy = Color(0xFFE53935);
const kAqiVeryUnhealthy = Color(0xFF8E24AA);
const kAqiHazardous = Color(0xFF800000);
