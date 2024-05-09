import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:vayu/utils/customToast.dart';



class BluetoothWidget extends StatefulWidget {
  const BluetoothWidget({Key? key}) : super(key: key);

  @override
  State<BluetoothWidget> createState() => _BluetoothWidgetState();
}

class _BluetoothWidgetState extends State<BluetoothWidget> {
  FlutterBluetoothSerial _bluetooth = FlutterBluetoothSerial.instance;

  BluetoothDevice? _device;
  bool _connected = false;
  bool _isButtonUnavailable = false;
  late BluetoothConnection connection; // Add this line
  late List<BluetoothDevice> _devicesList = []; // Add this line
  late BluetoothState _bluetoothState; // Add this line

  @override
  void initState() {
    super.initState();
    _bluetoothState = BluetoothState.UNKNOWN; // Initialize _bluetoothState
    enableBluetooth();
  }

  Future<void> enableBluetooth() async {
    await FlutterBluetoothSerial.instance.requestEnable();
    getPairedDevices();
  }

  Future<void> getPairedDevices() async {
    List<BluetoothDevice> devices = await _bluetooth.getBondedDevices();
    setState(() {
      _devicesList = devices;
      _device = devices.isNotEmpty ? devices.first : null;
    });
  }

  void _connect() async {
    if (_device != null) {
      await BluetoothConnection.toAddress(_device!.address).then((_connection) {
        setState(() {
          connection = _connection;
          _connected = true;
        });
      }).catchError((error) {
        print('Cannot connect, exception occurred');
        print(error);
      });
    } else {
      CustomToast.showErrorMsg('No device selected');
    }
  }

  void _disconnect() async {
    if (_connected) {
      await connection.close();
      setState(() {
        _connected = false;
      });
      CustomToast.showErrorMsg('Device disconnected');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Switch(
          value: _bluetoothState.isEnabled,
          onChanged: (bool value) async {
            if (value) {
              await FlutterBluetoothSerial.instance.requestEnable();
            } else {
              await FlutterBluetoothSerial.instance.requestDisable();
              _disconnect();
            }
            await getPairedDevices();
          },
        ),
        DropdownButton(
          items: _devicesList.map((device) {
            return DropdownMenuItem(
              value: device,
              child: Text(device.name ?? 'NONE'),
            );
          }).toList(),
          onChanged: (value) => setState(() => _device = value),
          value: _device,
        ),
        SizedBox(
          width: 200,
          child: ElevatedButton(
            onPressed: _isButtonUnavailable
                ? null
                : _connected
                    ? _disconnect
                    : _connect,
            child: Text(_connected ? 'Disconnect' : 'Connect'),
          ),
        )
      ],
    );
  }
}
