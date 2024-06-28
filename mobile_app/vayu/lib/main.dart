import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vayu/auth/Screens/Login/login_screen.dart';
import 'package:vayu/auth/Screens/Signup/signup_screen.dart';
import 'package:vayu/auth/Screens/Welcome/welcome_screen.dart';
import 'package:vayu/auth/Screens/forgot_password/forgot_password.dart';
import 'package:vayu/auth/pin/input_pin.dart';
import 'package:vayu/provider/bluetooth_manager.dart';
import 'package:vayu/provider/fetch_data_background.dart';
import 'package:vayu/provider/user_provider.dart';
import 'package:vayu/screen/BLE/ble_screen.dart';
import 'package:vayu/screen/BLE/screens/data_display_screen.dart';
import 'package:vayu/screen/IOT_DATA/data_showing.dart';
import 'package:vayu/screen/change_password_screen.dart';
import 'package:vayu/screen/edit_profile_screen.dart';
import 'package:vayu/screen/home_screen.dart';
import 'package:vayu/screen/map_screen.dart';
import 'package:vayu/screen/profile_screen.dart';
import 'package:vayu/screen/Modes/route_screen.dart';
import 'package:vayu/screen/select_screen.dart';
import 'package:vayu/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterBluePlus.setLogLevel(LogLevel.verbose, color: true);

  // Initialize SharedPreferences
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Fetch data in the background
  // await fetchDataInBackground();

  // Initialize background service
  // await initializeServices();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider<BluetoothManager>(
            create: (_) => BluetoothManager()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {



  const MyApp({Key? key}) : super(key: key);



  
  Widget getWidget() {
    return Consumer<BluetoothManager>(
      builder: (context, bluetoothManager, child) {
        return bluetoothManager.connectedDevice != null
            ? DataShowing()
            : SelectScreen();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vayu',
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
      initialRoute: '/home',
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
      },
    );
  }
}
