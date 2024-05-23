import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:vayu/screen/BLE/ble_screen.dart';
// import 'package:vayu/screen/data_screen.dart';
import 'package:vayu/screen/map_screen.dart';
import 'package:vayu/screen/profile_screen.dart';

import 'screen/IOT_DATA/data_showing.dart';

const kPrimaryColor = Color(0xFF6F35A5);
const kPrimaryLightColor = Color(0xFFF1E6FF);


const greenColor =Color.fromARGB(
                    255,
                    46,
                    164,
                    106,
                  ) ;

const double defaultPadding = 16.0;

class ApiConstants {
  static String baseUrl = "http://10.0.2.2:2610";
}

const List<Widget> widgets = [
  MapScreen(),
  DataShowing(),
  // DataScreen(),

  FlutterBlueApp(),
  ProfileScreen(),
];
