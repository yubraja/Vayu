import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/core/models/user.dart';
import 'package:vayu/features/device/application/bluetooth_manager.dart';
import 'package:vayu/features/device/data/device_repository.dart';
import 'package:vayu/core/storage/secure_storage.dart';
import 'package:vayu/shared/widgets/app_toast.dart';

class SensorDataScreen extends StatefulWidget {
  final BluetoothDevice device;

  const SensorDataScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<SensorDataScreen> createState() => _SensorDataScreenState();
}

class _SensorDataScreenState extends State<SensorDataScreen> {
  List<int> _data = [];
  Map<String, dynamic> _iotData = {}; // Store API data
  String mode = 'ble'; // Default mode

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('mode')) {
        setState(() {
          mode = args['mode'];
        });
        if (mode == 'stationary') {
          getUser();
        } else {
          _startListeningToCharacteristics(); // Fetch Bluetooth data
        }
      } else {
        _startListeningToCharacteristics(); // Default to Bluetooth data
      }
    });
  }

  void getUser() async {
    User? user = await TokenStorage.getUser();
    if (user?.deviceId == null && mounted) {
      CustomToast.showErrorMsg('Unable to get Device Data');
      if (mounted) {
        Navigator.pop(context);
      }
      return;
    }
    if (user != null && user.deviceId != null) {
      _fetchIotData(user.deviceId!); // Fetch API data for stationary mode
    }
  }

  Future<void> _fetchIotData(String deviceId) async {
    Timer.periodic(const Duration(minutes: 1), (timer) async {
      try {
        if (!mounted) return; // Check if the widget is still active
        Map<String, dynamic> data = await DeviceIot().fetchDataIot(deviceId);
        if (!mounted) return; // Check again before setting state
        setState(() {
          _iotData = data;
        });
      } catch (e) {
        if (mounted) {
          // CustomToast.showErrorMsg("Error fetching IoT data: $e");
        }
      }
    });
  }

  void _startListeningToCharacteristics() {
    final bluetoothManager =
        Provider.of<BluetoothManager>(context, listen: false);
    bluetoothManager.connectToDevice(widget.device).then((_) {
      bluetoothManager.addListener(_updateData);
    }).catchError((e) {
      if (mounted) {
        CustomToast.showErrorMsg("Service discovery failed: $e");
      }
    });
  }

  void _updateData() {
    final bluetoothManager =
        Provider.of<BluetoothManager>(context, listen: false);
    if (mounted) {
      setState(() {
        _data = bluetoothManager.data;
      });
    }
  }

  Future<void> _disconnectFromDevice() async {
    final bluetoothManager =
        Provider.of<BluetoothManager>(context, listen: false);
    try {
      await bluetoothManager.disconnect();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('device_id');

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }

      if (mounted) {
        CustomToast.showSuccessMsg('Disconnected from device');
      }
    } catch (e) {
      if (mounted) {
        CustomToast.showErrorMsg('Failed to disconnect');
      }
    }
  }

  @override
  void dispose() {
    final bluetoothManager =
        Provider.of<BluetoothManager>(context, listen: false);
    bluetoothManager.removeListener(_updateData);
    _disconnectFromDevice();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/home', (route) => false);
            }
          },
          icon: const Icon(Icons.arrow_back, color: kPrimaryColor),
        ),
        title: const Text(
          'Device Data',
          style: TextStyle(
            color: kPrimaryColor,
            fontWeight: FontWeight.w500,
            fontSize: 20.0,
          ),
        ),
        actions: [
          mode != 'stationary'
              ? IconButton(
                  onPressed: _disconnectFromDevice,
                  icon: const Icon(Icons.bluetooth_disabled),
                )
              : const SizedBox()
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Flexible(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                children: [
                  _buildDataContainer(
                    'PM2.5',
                    mode == 'stationary'
                        ? _iotData['pmvalue'] ?? "--"
                        : _data.isNotEmpty
                            ? _data[0]
                            : "--",
                    Icons.air,
                  ),
                  _buildDataContainer(
                    'Temperature',
                    mode == 'stationary'
                        ? _iotData['temperature'] ?? "--"
                        : _data.length > 1
                            ? _data[1]
                            : "--",
                    Icons.thermostat,
                  ),
                  _buildDataContainer(
                    'Humidity',
                    mode == 'stationary'
                        ? _iotData['humidity'] ?? "--"
                        : _data.length > 2
                            ? _data[2]
                            : "--",
                    Icons.water_drop,
                  ),
                  _buildDataContainer(
                    'Value 4',
                    mode == 'stationary'
                        ? "--" // Assuming Value 4 is not available in stationary mode
                        : _data.length > 3
                            ? _data[3]
                            : "--",
                    Icons.waves,
                  ),
                ],
              ),
            ),
            mode != 'stationary'
                ? SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      onPressed: _disconnectFromDevice,
                      child: const Text(
                        'Disconnect from Device',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                : const SizedBox()
          ],
        ),
      ),
    );
  }

  Widget _buildDataContainer(String label, dynamic value, IconData icon) {
    return Card(
      elevation: 5.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: kPrimaryColor,
                size: 40.0,
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w500,
                    color: kPrimaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
