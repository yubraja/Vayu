import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/main.dart';
import 'package:vayu/provider/bluetooth_manager.dart';
import 'package:vayu/screen/home_screen.dart';
import 'package:vayu/utils/customToast.dart';

class DataDisplayScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DataDisplayScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<DataDisplayScreen> createState() => _DataDisplayScreenState();
}

class _DataDisplayScreenState extends State<DataDisplayScreen> {
  List<int> _data = [];

  @override
  void initState() {
    super.initState();
    _startListeningToCharacteristics();
  }

  void _startListeningToCharacteristics() {
    final bluetoothManager =
        Provider.of<BluetoothManager>(context, listen: false);

    bluetoothManager.connectToDevice(widget.device).then((_) {
      // Access data directly from BluetoothManager
      _data = bluetoothManager.data;
    }).catchError((e) {
      CustomToast.showErrorMsg("Service discovery failed: $e");
    });
  }

  Future<void> _disconnectFromDevice() async {
    final bluetoothManager =
        Provider.of<BluetoothManager>(context, listen: false);

    try {
      await bluetoothManager.disconnect();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('device_id');

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MyApp()),
          (route) => false,
        );
      }

      CustomToast.showSuccessMsg('Disconnected from device');
    } catch (e) {
      CustomToast.showErrorMsg('Failed to disconnect: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bluetoothManager = Provider.of<BluetoothManager>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => MyApp()),
              (route) => false,
            );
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
          IconButton(
            onPressed: _disconnectFromDevice,
            icon: const Icon(Icons.bluetooth_disabled),
          ),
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
                    bluetoothManager.data.isNotEmpty
                        ? bluetoothManager.data[0]
                        : 0,
                    Icons.air,
                  ),
                  _buildDataContainer(
                    'Temperature',
                    bluetoothManager.data.length > 1
                        ? bluetoothManager.data[1]
                        : 0,
                    Icons.thermostat,
                  ),
                  _buildDataContainer(
                    'Humidity',
                    bluetoothManager.data.length > 2
                        ? bluetoothManager.data[2]
                        : 0,
                    Icons.water_drop,
                  ),
                  _buildDataContainer(
                    'Value 4',
                    bluetoothManager.data.length > 3
                        ? bluetoothManager.data[3]
                        : 0,
                    Icons.waves,
                  ),
                ],
              ),
            ),
            SizedBox(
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
                child: Text(
                  'Disconnect from Device',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataContainer(String label, int value, IconData icon) {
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
