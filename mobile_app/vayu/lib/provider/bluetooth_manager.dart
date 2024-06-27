import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/foundation.dart';

class BluetoothManager extends ChangeNotifier {
  static final BluetoothManager _instance = BluetoothManager._internal();

  factory BluetoothManager() => _instance;

  BluetoothManager._internal();

  BluetoothDevice? connectedDevice;
  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  StreamSubscription<List<ScanResult>>? _scanResultsSubscription;
  StreamSubscription<bool>? _isScanningSubscription;
  StreamSubscription<List<int>>?
      _dataSubscription; // Stream subscription for data

  List<int> _data = []; // List to store received data

  List<ScanResult> get scanResults => _scanResults;
  bool get isScanning => _isScanning;
  List<int> get data => _data; // Getter for accessing the data

  Future<void> startScan() async {
    try {
      _scanResultsSubscription = FlutterBluePlus.scanResults.listen((results) {
        _scanResults = results;
        notifyListeners();
      }, onError: (e) {
        print("Error scanning: $e");
      });

      _isScanningSubscription = FlutterBluePlus.isScanning.listen((state) {
        _isScanning = state;
        notifyListeners();
      });

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    } catch (e) {
      print("Start Scan Error: $e");
    }
  }

  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
      _scanResultsSubscription?.cancel();
      _isScanningSubscription?.cancel();
    } catch (e) {
      print("Stop Scan Error: $e");
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      connectedDevice = device;

      // Example: Start listening to characteristics and receiving data
      connectedDevice!.discoverServices().then((services) {
        for (BluetoothService service in services) {
          for (BluetoothCharacteristic characteristic
              in service.characteristics) {
            if (characteristic.uuid.toString() ==
                'beb5483e-36e1-4688-b7f5-ea07361b26a8') {
              characteristic.setNotifyValue(true);
              _dataSubscription = characteristic.value.listen((value) {
                _data = value;
                print("Hey data");
                print(_data);
                notifyListeners();
              });
            }
          }
        }
      });

      notifyListeners();
    } catch (e) {
      print('Error connecting to device: $e');
      throw e;
    }
  }

  Future<void> disconnect() async {
    if (connectedDevice != null) {
      await connectedDevice!.disconnect();
      connectedDevice = null;
      _data.clear(); // Clear data when disconnecting
      _dataSubscription?.cancel(); // Cancel data stream subscription
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _scanResultsSubscription?.cancel();
    _isScanningSubscription?.cancel();
    _dataSubscription?.cancel(); // Cancel data stream subscription
    connectedDevice?.disconnect();
    super.dispose();
  }
}
