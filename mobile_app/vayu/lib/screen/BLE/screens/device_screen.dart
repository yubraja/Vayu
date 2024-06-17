import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'data_display_screen.dart';

class DeviceScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DeviceScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  BluetoothConnectionState _connectionState =
      BluetoothConnectionState.disconnected;
  bool _isNavigating = false;
  StreamSubscription<BluetoothConnectionState>? _deviceStateSubscription;

  @override
  void initState() {
    super.initState();
    _connectToDevice();
  }

  @override
  void dispose() {
    _deviceStateSubscription?.cancel();
    super.dispose();
  }

  Future<void> _connectToDevice() async {
    try {
      await widget.device.connect();
      setState(() {
        _connectionState = BluetoothConnectionState.connected;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connected to device')),
      );

      // Listen to device state
      _deviceStateSubscription = widget.device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.connected && !_isNavigating) {
          _startListeningToCharacteristics();
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to connect: $e')),
      );
    }
  }

  void _startListeningToCharacteristics() {
    widget.device.discoverServices().then((services) {
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.uuid.toString() ==
              "beb5483e-36e1-4688-b7f5-ea07361b26a8") {
            characteristic.value.listen((value) {
              if (!_isNavigating) {
                _isNavigating = true;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DataDisplayScreen(
                        device: widget.device, initialData: value),
                  ),
                );
              }
            });
            characteristic.setNotifyValue(true);
          }
        }
      }
    });
  }

  Future<void> _disconnectFromDevice() async {
    try {
      await widget.device.disconnect();
      setState(() {
        _connectionState = BluetoothConnectionState.disconnected;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Disconnected from device')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to disconnect: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.name),
        actions: [
          IconButton(
            onPressed: () {
              if (_connectionState == BluetoothConnectionState.connected) {
                _disconnectFromDevice();
              } else {
                _connectToDevice();
              }
            },
            icon: Icon(
              _connectionState == BluetoothConnectionState.connected
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connection State: $_connectionState'),
            if (_connectionState == BluetoothConnectionState.connected)
              const Text('Receiving data...'),
          ],
        ),
      ),
    );
  }
}
