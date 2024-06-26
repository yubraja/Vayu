import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BluetoothManager {
  static final BluetoothManager _instance = BluetoothManager._internal();

  factory BluetoothManager() {
    return _instance;
  }

  BluetoothManager._internal();

  BluetoothDevice? _connectedDevice;
  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  late StreamSubscription<List<ScanResult>> _scanResultsSubscription;
  late StreamSubscription<bool> _isScanningSubscription;
  StreamController<List<ScanResult>> _scanResultsController =
      StreamController<List<ScanResult>>.broadcast();

  BluetoothDevice? get connectedDevice => _connectedDevice;
  List<ScanResult> get scanResults => _scanResults;
  bool get isScanning => _isScanning;

  Stream<List<ScanResult>> get scanResultsStream =>
      _scanResultsController.stream;

  Future<void> startScan() async {
    try {
      _scanResultsSubscription = FlutterBluePlus.scanResults.listen((results) {
        _scanResults = results;
        _scanResultsController.add(results);
      }, onError: (e) {
        print("Error scanning: $e");
      });

      _isScanningSubscription = FlutterBluePlus.isScanning.listen((state) {
        _isScanning = state;
      });

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    } catch (e) {
      print("Start Scan Error: $e");
    }
  }

  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
      _scanResultsSubscription.cancel();
      _isScanningSubscription.cancel();
    } catch (e) {
      print("Stop Scan Error: $e");
    }
  }

  Future<void> connectToDevice(String deviceId) async {
    if (_connectedDevice != null &&
        _connectedDevice!.id.toString() == deviceId) {
      // Already connected to the desired device
      return;
    }

    try {
      // Disconnect any existing connection
      await disconnect();

      // Scan for devices and find the one with matching ID
      await startScan(); // Start scanning
      await Future.delayed(Duration(seconds: 10)); // Adjust delay as needed

      // Find the device with the specified ID in scan results
      ScanResult? scanResult = _scanResults.firstWhere(
        (result) => result.device.id.toString() == deviceId,
      );

      if (scanResult != null) {
        // Connect to the found device
        await scanResult.device.connect();
        _connectedDevice = scanResult.device;
        await saveDeviceId(deviceId);
      } else {
        print('Device not found');
      }
    } catch (e) {
      print('Error connecting to device: $e');
    } finally {
      await stopScan(); // Stop scanning after attempting to connect
    }
  }

  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
      await clearSavedDeviceId();
    }
  }

  Future<void> saveDeviceId(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('device_id', deviceId);
  }

  Future<void> clearSavedDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('device_id');
  }

  void dispose() {
    _scanResultsSubscription.cancel();
    _isScanningSubscription.cancel();
    _scanResultsController.close();
    _connectedDevice?.disconnect();
  }
}
