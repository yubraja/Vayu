import 'package:flutter/material.dart';
import '../widgets/map.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Vayu'),
          leading: IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {},
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {},
            ),
            SizedBox(
              width: 5,
            )
          ],
          centerTitle: true,
        ),
        body: const Center(
          child: MapScreen(),
        ));
  }
}
