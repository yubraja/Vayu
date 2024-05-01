import 'package:flutter/material.dart';
import 'package:vayu/auth/Screens/Login/login_screen.dart';
import 'package:vayu/auth/Screens/Signup/signup_screen.dart';
import 'package:vayu/auth/Screens/Welcome/welcome_screen.dart';
import 'package:vayu/auth/Screens/forgot_password/forgot_password.dart';
import 'package:vayu/auth/pin/input_pin.dart';
import 'package:vayu/screen/ble_screen.dart';
import './screen/homepage.dart';

import './widgets/map.dart';
// import './provider/background_services.dart';
import './constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await initializeService();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vayu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          primaryColor: kPrimaryColor,
          scaffoldBackgroundColor: Colors.white,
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
              borderRadius: BorderRadius.all(Radius.circular(30)),
              borderSide: BorderSide.none,
            ),
          )),
      home: const HomePage(),
      initialRoute: '/ble_screen',
      routes: {
        // '/': (context) => const MapScreen(),
        '/welcome': (context) => const WelcomeScreen(),

        '/map_screen': ((context) => const MapScreen()),
        //'/welcome
        '/verifypin': (context) => const InputPin(),

        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),

        '/forgot_password': (context) => const ForgotPassword(),
        '/ble_screen': (context) => BLEScreen(),
      },
    );
  }
}
