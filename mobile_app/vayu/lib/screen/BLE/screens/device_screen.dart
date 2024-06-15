import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/screen/BLE/utils/extra.dart';

class DeviceScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DeviceScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  BluetoothConnectionState _connectionState =
      BluetoothConnectionState.disconnected;
  int? _rssi;

  late StreamSubscription<BluetoothConnectionState>
      _connectionStateSubscription;

  @override
  void initState() {
    super.initState();

    _connectionStateSubscription =
        widget.device.connectionState.listen((state) {
      setState(() {
        _connectionState = state;
      });
      if (state == BluetoothConnectionState.connected && _rssi == null) {
        widget.device.readRssi().then((value) {
          setState(() {
            _rssi = value;
          });
        });
      }
    });
  }

  @override
  void dispose() {
    _connectionStateSubscription.cancel();
    super.dispose();
  }

  Future<void> _connectToDevice() async {
    try {
      await widget.device.connectAndUpdateStream();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connected to device')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to connect: $e')),
      );
    }
  }

  Future<void> _disconnectFromDevice() async {
    try {
      await widget.device.disconnectAndUpdateStream();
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
        title: Text(widget.device.platformName),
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
            const SizedBox(height: 8),
            if (_rssi != null) Text('RSSI: $_rssi dBm'),
          ],
        ),
      ),
    );
  }
}
