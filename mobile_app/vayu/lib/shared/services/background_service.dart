import 'dart:async';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vayu/features/device/application/bluetooth_manager.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:vayu/core/storage/secure_storage.dart';

const notificationChannelId = 'my_foreground';
const notificationId = 888;

// For background services
Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  AndroidNotificationChannel channel = const AndroidNotificationChannel(
    notificationChannelId, // id
    'VAYU', // title
    description: 'Checking the Connection of Vayu .', // description
    importance: Importance.low, // importance must be at low or higher level
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await service.configure(
    iosConfiguration: IosConfiguration(),
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,
      autoStart: true,
      notificationChannelId: notificationChannelId,
      initialNotificationTitle: 'Vayu SERVICE',
      initialNotificationContent: 'Initializing',
      foregroundServiceNotificationId: notificationId,
    ),
  );

  await service.startService();
}

@pragma('vm:entry-point')
Future<void> onStart(ServiceInstance service) async {
  final BluetoothManager bluetoothManager = BluetoothManager();
  bool isConnected = false;

  // Simulate connecting to a known device
  String? deviceId = await TokenStorage.getDeviceId();
  if (deviceId != null) {
    List<BluetoothDevice> devices = await FlutterBluePlus.connectedDevices;
    BluetoothDevice? knownDevice = devices.firstWhere(
      (device) => device.remoteId.toString() == deviceId,
    );

    await bluetoothManager.connectToDevice(knownDevice);
    if (knownDevice.isConnected) {
      isConnected = true;
    }
  }

  if (!isConnected) {
    service.stopSelf();
    return;
  }

  // Set up periodic task to make API calls
  Timer.periodic(const Duration(seconds: 30), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
            FlutterLocalNotificationsPlugin();

        flutterLocalNotificationsPlugin.show(
          notificationId,
          'Bluetooth Connection',
          'Bluetooth Connection: ${bluetoothManager.connectedDevice != null}', // Display connection status
          const NotificationDetails(
            android: AndroidNotificationDetails(
              notificationChannelId,
              'Vayu Service',
              icon:
                  '@drawable/splash', // Ensure this icon exists in your project
              ongoing: true,
            ),
          ),
        );

        // Perform API call with Bluetooth data
        if (isConnected && bluetoothManager.data.isNotEmpty) {
          await bluetoothManager.saveToAPI(
            bluetoothManager.data[0].toString(),
            bluetoothManager.data[1].toString(),
            bluetoothManager.data[2].toString(),
          );
        }
      }
    }
  });
}
