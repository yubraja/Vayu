import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_ios/flutter_background_service_ios.dart';

Future<void> fetchDataInBackground() async {
  final prefs = await SharedPreferences.getInstance();
  final deviceId = prefs.getString('device_id');

  if (deviceId != null) {
    BluetoothDevice? targetDevice;

    // Start scanning for devices
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

    // Listen to scan results and find the target device
    StreamSubscription<List<ScanResult>>? scanSubscription;
    scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (var result in results) {
        if (result.device.id.toString() == deviceId) {
          targetDevice = result.device;
          await scanSubscription
              ?.cancel(); // Stop scanning once target is found
          break;
        }
      }

      if (targetDevice != null) {
        try {
          // Connect to the device
          await targetDevice!.connect();
          // Discover services and characteristics
          List<BluetoothService> services =
              await targetDevice!.discoverServices();
          for (var service in services) {
            for (var characteristic in service.characteristics) {
              if (characteristic.uuid.toString() ==
                  "beb5483e-36e1-4688-b7f5-ea07361b26a8") {
                await characteristic.setNotifyValue(true);
                characteristic.value.listen((value) {
                  // Save value to local storage
                  saveData(value);
                });
              }
            }
          }
        } catch (e) {
          print("Error connecting to device: $e");
        }
      } else {
        print("Device with ID $deviceId not found.");
      }
    });

    // Stop scanning after timeout
    await Future.delayed(const Duration(seconds: 15));
    await FlutterBluePlus.stopScan();
    await scanSubscription?.cancel(); // Cancel subscription explicitly
  }
}

Future<void> saveData(List<int> value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(
      'device_data', value.map((e) => e.toString()).toList());
}

Future<void> initializeServices() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: true,
      isForegroundMode: true,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: true,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );
}

void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final deviceId = prefs.getString('device_id');

  if (deviceId != null) {
    BluetoothDevice? targetDevice;

    // Start scanning for devices
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

    // Listen to scan results and find the target device
    StreamSubscription<List<ScanResult>>? scanSubscription;
    scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (var result in results) {
        if (result.device.id.toString() == deviceId) {
          targetDevice = result.device;
          await scanSubscription
              ?.cancel(); // Stop scanning once target is found
          break;
        }
      }

      if (targetDevice != null) {
        try {
          // Connect to the device
          await targetDevice!.connect();
          // Discover services and characteristics
          List<BluetoothService> services =
              await targetDevice!.discoverServices();
          for (var service in services) {
            for (var characteristic in service.characteristics) {
              if (characteristic.uuid.toString() ==
                  "beb5483e-36e1-4688-b7f5-ea07361b26a8") {
                await characteristic.setNotifyValue(true);
                characteristic.value.listen((value) {
                  // Save value to local storage
                  saveData(value);
                });
              }
            }
          }
        } catch (e) {
          print("Error connecting to device: $e");
        }
      } else {
        print("Device with ID $deviceId not found.");
      }
    });

    // Stop scanning after timeout
    await Future.delayed(const Duration(seconds: 15));
    await FlutterBluePlus.stopScan();
    await scanSubscription?.cancel(); // Cancel subscription explicitly
  }
}

bool onIosBackground(ServiceInstance service) {
  WidgetsFlutterBinding.ensureInitialized();
  return true;
}
