import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import 'package:vayu/auth/Screens/Login/login_screen.dart';
import 'package:vayu/auth/Screens/Signup/signup_screen.dart';
import 'package:vayu/auth/Screens/Welcome/welcome_screen.dart';
import 'package:vayu/auth/Screens/forgot_password/forgot_password.dart';
import 'package:vayu/auth/pin/input_pin.dart';
import 'package:vayu/config/http_overrides.dart';
import 'package:vayu/provider/background_services.dart';
import 'package:vayu/provider/bluetooth_manager.dart';
import 'package:vayu/screen/BLE/ble_screen.dart';
import 'package:vayu/screen/BLE/screens/data_display_screen.dart';
import 'package:vayu/screen/IOT_DATA/data_showing.dart';
import 'package:vayu/screen/IOT_DATA/favorites_more.dart';
import 'package:vayu/screen/change_password_screen.dart';
import 'package:vayu/screen/colors_theory.dart';
import 'package:vayu/screen/edit_profile_screen.dart';
import 'package:vayu/screen/home_screen.dart';
import 'package:vayu/screen/map_screen.dart';
import 'package:vayu/screen/profile_screen.dart';
import 'package:vayu/screen/Modes/route_screen.dart';
import 'package:vayu/screen/select_screen.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/screen/splash_screen.dart';
import 'package:vayu/services/notification_service.dart';

import 'package:vayu/services/tokenStorage.dart';

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  FlutterBluePlus.setLogLevel(LogLevel.verbose, color: true);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BluetoothManager()),
      ],
      child: const MyApp(),
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Initialize notification services
    NotificationServices.askForNotificationPermission();
    NotificationServices.init();

    // Connect to the Bluetooth device and initialize background service
    connectToDeviceAndInitializeService();
  }

  Future<void> connectToDeviceAndInitializeService() async {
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

    if (isConnected) {
      await initializeService();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vayu',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        scaffoldBackgroundColor: const Color.fromARGB(255, 250, 249, 249),
        primaryTextTheme: const TextTheme(
          bodyMedium: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          titleSmall: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
          titleLarge: TextStyle(
            color: kPrimaryColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: kPrimaryColor,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            foregroundColor: Colors.white,
            backgroundColor: kPrimaryColor,
            shape: const StadiumBorder(),
            maximumSize: const Size(double.infinity, 56),
            minimumSize: const Size(double.infinity, 56),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: kPrimaryLightColor,
          iconColor: kPrimaryColor,
          prefixIconColor: kPrimaryColor,
          contentPadding: EdgeInsets.symmetric(
              horizontal: defaultPadding, vertical: defaultPadding),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      initialRoute: '/splash_screen',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/selectScreen': (context) => const SelectScreen(),
        '/home': (context) => const HomeScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/map_screen': (context) => const MapScreen(),
        '/route_screen': (context) => const RouteMapScreen(),
        '/verifypin': (context) => const InputPin(),
        '/ble_screen': (context) => const BLEScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/forgot_password': (context) => const ForgotPassword(),
        '/profile_screen': (context) => const ProfileScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
        '/change_password': (context) => const ChangePasswordScreen(),
        '/data_showing': (context) => const DataShowing(),
        '/favorites_more': (context) => const FavoritesMore(),
        '/data_display': (context) =>
            DataDisplayScreen(device: BluetoothDevice.fromId("123")),
        '/splash_screen': (context) => SplashScreen(),
        '/colors_theory': (context) => ColorsTheory()
      },
    );
  }
}
