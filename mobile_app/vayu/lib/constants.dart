import 'package:flutter/material.dart';
import 'package:vayu/screen/data_screen.dart';
import 'package:vayu/screen/map_screen.dart';
import 'package:vayu/screen/profile_screen.dart';

const kPrimaryColor = Color(0xFF6F35A5);
const kPrimaryLightColor = Color(0xFFF1E6FF);

const double defaultPadding = 16.0;

class ApiConstants {
  static String baseUrl = "http://10.0.2.2:8000";
}

const List<Widget> widgets = [
  MapScreen(),
  MapScreen(),
  DataScreen(),
  ProfileScreen(),
];
