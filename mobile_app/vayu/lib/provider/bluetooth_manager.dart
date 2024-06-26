import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vayu/services/tokenStorage.dart';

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

  List<int> _data = [];
  late StreamSubscription<List<int>> _dataSubscription;
  StreamController<List<int>> _dataController =
      StreamController<List<int>>.broadcast();

  BluetoothDevice? get connectedDevice => _connectedDevice;
  List<ScanResult> get scanResults => _scanResults;
  bool get isScanning => _isScanning;
  List<int> get data => _data;
  Stream<List<int>> get dataStream => _dataController.stream;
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

      // Start scanning for devices
      await startScan();

      // Wait for scanning to complete or adjust timing as needed
      await Future.delayed(Duration(seconds: 10));

      // Find the device with the specified ID in scan results
      ScanResult? scanResult = _scanResults.firstWhere(
        (result) => result.device.id.toString() == deviceId,
        orElse: () => throw Exception(
            'Device with ID $deviceId is not found'), // Return null if device not found
      );

      if (scanResult != null) {
        // Connect to the found device
        await scanResult.device.connect();
        _connectedDevice = scanResult.device;
        await TokenStorage.saveDeviceId(deviceId);

        // Start listening to characteristics
        _startListeningToCharacteristics();
      } else {
        throw Exception('Device with ID $deviceId not found');
      }
    } catch (e) {
      print('Error connecting to device: $e');
      throw e; // Rethrow the exception to propagate it further
    } finally {
      await stopScan(); // Stop scanning after attempting to connect
    }
  }

  void _startListeningToCharacteristics() {
    if (_connectedDevice == null) {
      return;
    }

    _connectedDevice!.discoverServices().then((services) {
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.uuid.toString() ==
              "beb5483e-36e1-4688-b7f5-ea07361b26a8") {
            _dataSubscription = characteristic.value.listen((value) {
              _data = value;
              _dataController.add(_data);
            });
            characteristic.setNotifyValue(true);
          }
        }
      }
    }).catchError((e) {
      print("Service discovery failed: $e");
    });
  }

  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
      await TokenStorage.clearSavedDeviceId();
      _dataSubscription.cancel();
    }
  }

  void dispose() {
    _scanResultsSubscription.cancel();
    _isScanningSubscription.cancel();
    _scanResultsController.close();
    _dataSubscription.cancel();
    _dataController.close();
    _connectedDevice?.disconnect();
  }

  
}
