import 'package:flutter/material.dart';
import 'package:vayu/utils/qualityDefine.dart';

Row iconVal({required IconData icon, required String value}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        icon,
        color: const Color.fromARGB(180, 0, 0, 0),
        size: 19,
      ),
      Text(
        ' $value',
        style: const TextStyle(
          fontSize: 14,
          color: Color.fromARGB(180, 0, 0, 0),
        ),
      ),
    ],
  );
}

Container cardContainer(String location, double aqi) {
  final String status = QualityDefine(aqi).keys.first;
  final Color color = QualityDefine(aqi).values.first;

  return Container(
    height: 110,
    width: 160, // Ensure these values are what you desire
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(15),
      boxShadow: const [
        BoxShadow(
          color: Colors.grey,
          blurRadius: 10,
          offset: Offset(0, 5),
        )
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(8.0), // Adjust padding to suit your needs
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 79,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white),
            ),
            child: Row(
              children: [
                Text(
                  ' $aqi',
                  style: const TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const Text(
                  ' PM2.5',
                  style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            status,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined,
                  color: Colors.white, size: 13),
              Flexible(
                child: Text(
                  ' $location',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w300,
                      color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Stack progressCircle(double progressValue) {
  final Color color = QualityDefine(progressValue).values.first;
  double percentage = progressValue / 150;

  return Stack(
    alignment: Alignment.center,
    children: [
      SizedBox(
        height: 55,
        width: 55,
        child: CircularProgressIndicator(
          backgroundColor: Colors.grey[300],
          strokeWidth: 8,
          value: percentage,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$progressValue',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text('PM2.5', style: TextStyle(fontSize: 9)),
        ],
      ),
    ],
  );
}
