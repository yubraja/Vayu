import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/main.dart';
import 'package:vayu/screen/home_screen.dart';
import 'package:vayu/utils/customToast.dart';

class DataDisplayScreen extends StatefulWidget {
  final BluetoothDevice device;
  final List<int> initialData;

  const DataDisplayScreen(
      {Key? key, required this.device, required this.initialData})
      : super(key: key);

  @override
  State<DataDisplayScreen> createState() => _DataDisplayScreenState();
}

class _DataDisplayScreenState extends State<DataDisplayScreen> {
  List<int> _data = [];
  late StreamSubscription<List<int>> _dataSubscription;

  @override
  void initState() {
    super.initState();
    _data = widget.initialData;
    _startListeningToCharacteristics();
  }

  void _startListeningToCharacteristics() {
    widget.device.discoverServices().then((services) {
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.uuid.toString() ==
              "beb5483e-36e1-4688-b7f5-ea07361b26a8") {
            _dataSubscription = characteristic.value.listen((value) {
              setState(() {
                _data = value;
              });
            });
            characteristic.setNotifyValue(true);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _dataSubscription.cancel();
    super.dispose();
  }

  Future<void> _disconnectFromDevice() async {
    try {
      await widget.device.disconnect();

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MyApp()),
        );
      }

      CustomToast.showErrorMsg('Disconnected from device');
    } catch (e) {
      CustomToast.showErrorMsg('Failed to disconnect: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            //push to HomeScreen()

            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyApp()),
            );
          },
          icon: const Icon(
            Icons.arrow_back,
            color: kPrimaryColor,
          ),
        ),
        title: const Text(
          'Device Data',
          style: TextStyle(
              color: kPrimaryColor,
              fontWeight: FontWeight.w500,
              fontSize: 20.0),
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
                      'PM2.5', _data.isNotEmpty ? _data[0] : 0, Icons.air),
                  _buildDataContainer('Temperature',
                      _data.length > 1 ? _data[1] : 0, Icons.thermostat),
                  _buildDataContainer('Humidity',
                      _data.length > 2 ? _data[2] : 0, Icons.water_drop),
                  _buildDataContainer(
                      'Value 4', _data.length > 3 ? _data[3] : 0, Icons.waves),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                          backgroundColor:
                              MaterialStateProperty.all(kPrimaryColor),
                        ) ??
                    ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                    ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyApp()),
                  );
                },
                child: const Text('Provide History'),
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
