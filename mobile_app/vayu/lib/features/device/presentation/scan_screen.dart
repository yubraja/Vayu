import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/features/device/application/bluetooth_manager.dart';
import 'package:vayu/shared/widgets/app_toast.dart';
import 'package:vayu/shared/widgets/shimmer_list.dart';
import './sensor_data_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BluetoothManager>().startScan();
  }

  @override
  void dispose() {
    context.read<BluetoothManager>().stopScan();
    super.dispose();
  }

  Future<void> onDeviceSelected(BluetoothDevice device) async {
    try {
      await context.read<BluetoothManager>().connectToDevice(device);
      CustomToast.showSuccessMsg("Connected to device");

      // Store device ID in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('device_id', device.id.toString());

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SensorDataScreen(
            device: device,
          ),
        ),
      );
    } catch (e) {
      CustomToast.showErrorMsg("Failed to connect: $e");
    }
  }

  Widget buildScanButton(BuildContext context) {
    final isScanning = context.watch<BluetoothManager>().isScanning;

    return FloatingActionButton(
      onPressed: isScanning
          ? context.read<BluetoothManager>().stopScan
          : context.read<BluetoothManager>().startScan,
      backgroundColor: isScanning ? Colors.red : kPrimaryColor,
      child: Icon(
        isScanning ? Icons.stop : Icons.search,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scanResults = context.watch<BluetoothManager>().scanResults;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacementNamed(context, '/home');
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: kPrimaryColor),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            ),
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
        body: scanResults.isEmpty
            ? ShimmerList()
            : ListView.builder(
                itemCount: scanResults.length,
                itemBuilder: (context, index) {
                  final result = scanResults[index];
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
                        onPressed: () => onDeviceSelected(result.device),
                        child: const Text('Connect'),
                      ),
                      onTap: () => onDeviceSelected(result.device),
                    ),
                  );
                },
              ),
        floatingActionButton: buildScanButton(context),
      ),
    );
  }
}
