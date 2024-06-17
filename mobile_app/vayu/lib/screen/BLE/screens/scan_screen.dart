import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/utils/customToast.dart';
import 'data_display_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  late StreamSubscription<List<ScanResult>> _scanResultsSubscription;
  late StreamSubscription<bool> _isScanningSubscription;

  @override
  void initState() {
    super.initState();

    _scanResultsSubscription = FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        _scanResults = results;
      });
    }, onError: (e) {
      CustomToast.showErrorMsg("Error: $e");
    });

    _isScanningSubscription = FlutterBluePlus.isScanning.listen((state) {
      setState(() {
        _isScanning = state;
      });
    });
  }

  @override
  void dispose() {
    _scanResultsSubscription.cancel();
    _isScanningSubscription.cancel();
    super.dispose();
  }

  Future<void> onScanPressed() async {
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    } catch (e) {
      CustomToast.showErrorMsg("Start Scan Error: $e");
    }
  }

  Future<void> onStopPressed() async {
    try {
      FlutterBluePlus.stopScan();
    } catch (e) {
      CustomToast.showErrorMsg("Stop Scan Error: $e");
    }
  }

  Future<void> onDeviceSelected(BluetoothDevice device) async {
    try {
      await device.connect();
      CustomToast.showSuccessMsg("Connected to device");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DataDisplayScreen(device: device, initialData: []),
        ),
      );
    } catch (e) {
      CustomToast.showErrorMsg("Failed to connect: $e");
    }
  }

  Widget buildScanButton(BuildContext context) {
    if (_isScanning) {
      return FloatingActionButton(
        onPressed: onStopPressed,
        backgroundColor: Colors.red,
        child: const Icon(Icons.stop),
      );
    } else {
      return FloatingActionButton(
        onPressed: onScanPressed,
        child: const Text("SCAN"),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: kPrimaryColor,
            ),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/select_screen', (route) => false)),
        title: const Text(
          'Find Devices',
          style: TextStyle(
            color: kPrimaryColor,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: onScanPressed,
        child: ListView.builder(
          itemBuilder: (context, index) {
            final result = _scanResults[index];
            return Padding(
              padding: const EdgeInsets.all(10.0),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: kPrimaryColor, width: 1),
                ),
                isThreeLine: true,
                leading: Icon(Icons.bluetooth),
                title: Text(result.device.name.isEmpty
                    ? "Unknown Device"
                    : result.device.name),
                subtitle: Text(result.device.id.toString()),
                trailing: TextButton(
                    onPressed: () {
                      onDeviceSelected(result.device);
                    },
                    child: Text('Connect')),
                onTap: () => onDeviceSelected(result.device),
              ),
            );
          },
          itemCount: _scanResults.length,
        ),
      ),
      floatingActionButton: buildScanButton(context),
    );
  }
}
