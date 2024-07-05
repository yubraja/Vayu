import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vayu/services/data_save_api.dart';
import 'package:vayu/services/tokenStorage.dart';

class BluetoothManager extends ChangeNotifier {
  static final BluetoothManager _instance = BluetoothManager._internal();

  //fetch location data

  factory BluetoothManager() => _instance;

  Position position = Position(
      longitude: 0,
      latitude: 0,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0);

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

  Timer? _apiTimer; // Timer to manage API calls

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
      int time = await TokenStorage.getRouteID() != null ? 30 : 100;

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

                print(_data);

                if (_apiTimer == null || !_apiTimer!.isActive) {
                  _apiTimer =
                      Timer.periodic(Duration(seconds: time), (timer) async {
                    if (_data.isNotEmpty) {
                      await saveToAPI(_data[0].toString(), _data[1].toString(),
                          _data[2].toString());
                    }
                  });
                }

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

  Future<void> getLocation() async {
    Position _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    position = _currentPosition;
  }

  Future<bool> saveToAPI(String? pm, String? temp, String? hum) async {
    try {
      await getLocation();

      // Check if position is null before using its properties
      if (position == null) {
        print('Position is null');
        return false;
      }

      print(
          'Saving data to API: pm=$pm, temp=$temp, hum=$hum, lat=${position.latitude}, lng=${position.longitude}, altitude=${position.altitude}');

      bool success = await DataSaveApi().saveDataToAPI(
        lat: position.latitude ?? 0,
        lng: position.longitude ?? 0,
        altitude: position.altitude ?? 0,
        pm: pm ?? '',
        temp: temp ?? '',
        hum: hum ?? '',
      );
      print('Data saved to API: $success');
      return success;
    } catch (e) {
      print('Error in saveToAPI: $e');
      return false;
    }
  }

  Future<void> disconnect() async {
    if (connectedDevice != null) {
      await connectedDevice!.disconnect();
      TokenStorage.clearRouteID();
      TokenStorage.clearSavedDeviceId();

      connectedDevice = null;
      _data.clear(); // Clear data when disconnecting
      _dataSubscription?.cancel(); // Cancel data stream subscription
      _apiTimer?.cancel(); // Cancel the API timer

      notifyListeners();
    }
  }

  @override
  void dispose() {
    _scanResultsSubscription?.cancel();
    _isScanningSubscription?.cancel();
    _dataSubscription?.cancel(); // Cancel data stream subscription
    connectedDevice?.disconnect();
    _apiTimer?.cancel(); // Cancel the API timer
    super.dispose();
  }
}
