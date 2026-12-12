import 'package:flutter/material.dart';
import 'package:vayu/core/theme/app_colors.dart';

class AqiColorGuideScreen extends StatelessWidget {
  const AqiColorGuideScreen({Key? key}) : super(key: key);

  // Helper function to build each ListTile
  Widget _buildColorTile(String range, String description, Color color) {
    return ListTile(
      style: ListTileStyle.drawer,
      title: Text(
        range,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: Colors.black,
        ),
      ),
      subtitle: Text(
        description,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey,
        ),
      ),
      trailing: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: kPrimaryColor,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Colors Theory'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildColorTile('0 - 12', 'Good', Colors.green),
          _buildColorTile('12.1 - 35.4', 'Moderate', Colors.yellow),
          _buildColorTile(
              '35.5 - 55.4', 'Unhealthy for Sensitive Groups', Colors.orange),
          _buildColorTile('55.5 - 150.4', 'Unhealthy', Colors.red),
          _buildColorTile('150.5 - 250.4', 'Very Unhealthy', Colors.purple),
          _buildColorTile(
              '> 250.4', 'Hazardous', Color.fromARGB(255, 128, 0, 0)),
        ],
      ),
    );
  }
}
