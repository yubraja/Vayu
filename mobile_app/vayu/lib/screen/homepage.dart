import 'package:flutter/material.dart';
import '../widgets/map.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Vayu'),
        ),
        body: const Center(
          child: MapScreen(),
        ));
  }
}
