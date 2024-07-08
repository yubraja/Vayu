import 'package:flutter/material.dart';

class SelectScreen extends StatelessWidget {
  const SelectScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/images/vayu_bg.png',
              height: 200,
              width: 200,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.popAndPushNamed(context, '/route_screen');
                      } else {
                        Navigator.pushNamed(context, '/route_screen');
                      }
                    },
                    child: const Text('Mobile Route Mode'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.popAndPushNamed(context, '/ble_screen');
                      } else {
                        Navigator.pushNamed(context, '/ble_screen');
                      }
                    },
                    child: const Text('Mobile Mode'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      Navigator.popAndPushNamed(context, '/data_display',
                          arguments: {'mode': 'stationary'});
                    },
                    child: const Text('Stationary Mode'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
