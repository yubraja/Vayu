import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/provider/bluetooth_manager.dart';
import 'package:vayu/screen/BLE/screens/data_display_screen.dart';
import 'package:vayu/screen/IOT_DATA/data_showing.dart';
import 'package:vayu/screen/map_screen.dart';
import 'package:vayu/screen/profile_screen.dart';
import 'package:vayu/screen/select_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              'Do you want to close the Vayu App?',
              style: TextStyle(fontSize: 18),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No'),
              ),
              TextButton(
                onPressed: () => SystemNavigator.pop(),
                child: Text('Yes'),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: kPrimaryColor,
          type: BottomNavigationBarType.fixed,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.data_saver_off_rounded),
              label: 'Air Quality',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined),
              label: 'Device',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_sharp),
              label: 'Profile',
            ),
          ],
        ),
        body: getWidget(selectedIndex),
      ),
    );
  }

  Widget getWidget(int index) {
    BluetoothManager bluetoothManager = Provider.of<BluetoothManager>(
      context,
    );
    switch (index) {
      case 0:
        return MapScreen();
      case 1:
        return DataShowing();
      case 2:
        return bluetoothManager.connectedDevice != null
            ? DataDisplayScreen(
                device: bluetoothManager.connectedDevice!,
              )
            : SelectScreen();
      case 3:
        return ProfileScreen();
      default:
        return SelectScreen();
    }
  }
}
