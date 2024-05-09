// import 'package:flutter/material.dart';
// import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
// import 'package:vayu/utils/customToast.dart';

// class BLEScreen extends StatefulWidget {
//   @override
//   _BLEScreenState createState() => _BLEScreenState();
// }

// class _BLEScreenState extends State<BLEScreen> {
//   final FlutterReactiveBle _flutterReactiveBle = FlutterReactiveBle();

//   late Stream<DiscoveredDevice> _deviceStream;

//   @override
//   void initState() {
//     super.initState();
//     _startScan();
//   }

//   void _startScan() {
//     _deviceStream = _flutterReactiveBle.scanForDevices(
//       withServices: [],
//       scanMode: ScanMode.lowPower,
//     );

//     _flutterReactiveBle.scanForDevices(
//       withServices: [],
//       scanMode: ScanMode.lowLatency,
//     ).listen((device) {
//       //code for handling results
//     }, onError: (dynamic error) {
//       // Handle a possible error
//       // Show error message
//       CustomToast.showErrorMsg('Turn on Bluetooth to scan devices');
//     });
//   }

//   void _connectToDevice(String deviceId, String deviceName) async {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Connect to $deviceName?'),
//           actions: <Widget>[
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: Text('CANCEL'),
//             ),
//             TextButton(
//               onPressed: () async {
//                 await _flutterReactiveBle
//                     .connectToAdvertisingDevice(
//                       id: deviceId,
//                       withServices: [],
//                       prescanDuration: const Duration(seconds: 5),
//                       connectionTimeout: const Duration(seconds: 2),
//                     )
//                     .first;

//                 // Show connection success message
//                 CustomToast.showSuccessMsg('Connected to $deviceName');

//                 Navigator.of(context).pop();
//               },
//               child: Text('CONNECT'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Bluetooth Devices'),
//       ),
//       body: StreamBuilder<DiscoveredDevice>(
//         stream: _deviceStream,
//         builder: (context, snapshot) {
//           if (snapshot.hasData) {
//             final device = snapshot.data!;
//             return ListTile(
//               title: Text(device.name ?? 'Unknown'),
//               subtitle: Text(device.id),
//               onTap: () =>
//                   _connectToDevice(device.id, device.name ?? 'Unknown'),
//             );
//           } else if (snapshot.hasError) {
//             return Center(
//               child: Text('Error: ${snapshot.error}'),
//             );
//           } else {
//             return Center(
//               child: CircularProgressIndicator(),
//             );
//           }
//         },
//       ),
//     );
//   }
// }
