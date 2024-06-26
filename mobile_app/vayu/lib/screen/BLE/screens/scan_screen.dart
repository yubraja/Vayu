import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/provider/bluetooth_manager.dart';
import 'package:vayu/utils/customToast.dart';
import 'data_display_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final BluetoothManager _bluetoothManager = BluetoothManager();

  @override
  void initState() {
    super.initState();
    _bluetoothManager.startScan();
  }

  @override
  void dispose() {
    _bluetoothManager.stopScan();
    super.dispose();
  }

  Future<void> onDeviceSelected(BluetoothDevice device) async {
    try {
      await device.connect();
      CustomToast.showSuccessMsg("Connected to device");

      // Store device ID in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('device_id', device.id.toString());

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DataDisplayScreen(device:device,),
        ),
      );
    } catch (e) {
      CustomToast.showErrorMsg("Failed to connect: $e");
    }
  }

  Widget buildScanButton(BuildContext context) {
    if (_bluetoothManager.isScanning) {
      return FloatingActionButton(
        onPressed: _bluetoothManager.stopScan,
        backgroundColor: Colors.red,
        child: const Icon(Icons.stop),
      );
    } else {
      return FloatingActionButton(
        onPressed: _bluetoothManager.startScan,
        child: const Text("SCAN"),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryColor),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, '/select_screen', (route) => false),
        ),
        title: const Text(
          'Find Devices',
          style: TextStyle(
            color: kPrimaryColor,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: StreamBuilder<List<ScanResult>>(
        stream: _bluetoothManager.scanResultsStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final results = snapshot.data!;
            return ListView.builder(
              itemBuilder: (context, index) {
                final result = results[index];
                return Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: kPrimaryColor, width: 1),
                    ),
                    isThreeLine: true,
                    leading: const Icon(Icons.bluetooth),
                    title: Text(result.device.name.isEmpty
                        ? "Unknown Device"
                        : result.device.name),
                    subtitle: Text(result.device.id.toString()),
                    trailing: TextButton(
                      onPressed: () {
                        onDeviceSelected(result.device);
                      },
                      child: const Text('Connect'),
                    ),
                    onTap: () => onDeviceSelected(result.device),
                  ),
                );
              },
              itemCount: results.length,
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButton: buildScanButton(context),
    );
  }
}
