


// class NotificationController
// {

//   static AndroidNotificationChannel channel = const AndroidNotificationChannel(
//     'Channel_id',
//     'Channel_title',
//     description: 'This channel is used for important notifications.',
//     importance: Importance.high,
//     playSound: true,
//   );

  


// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();




// void showNotificationBasedOnQuality(double pmValue) {
//     // Define thresholds based on your air quality categories
//     if (pmValue <= 12.0 || (pmValue > 12.0 && pmValue <= 35.4)) {
//       _showNotification(
//           title: 'Air Quality Notification',
//           body: 'Current air quality is good to moderate.');
//     } else if (pmValue > 55.4) {
//       _showNotification(
//           title: 'Air Quality Alert',
//           body: 'Air quality has reached unhealthy levels.');
//     }
//   }

//   Future<void> _showNotification(
//       {required String title, required String body}) async {
//     const AndroidNotificationDetails androidPlatformChannelSpecifics =
//         AndroidNotificationDetails(
//       'sensor_data_notifications',
//       'Sensor Data Notifications',
//       channelDescription: 'Notifications for sensor data changes',
//       playSound: true,
//       importance: Importance.max,
//       priority: Priority.high,
//       showWhen: false,
//     );
//     const NotificationDetails platformChannelSpecifics =
//         NotificationDetails(android: androidPlatformChannelSpecifics);
//     await flutterLocalNotificationsPlugin.show(
//       0, // Notification ID
//       title,
//       body,
//       platformChannelSpecifics,
//       payload: 'sensor_data',
//     );
//   }

//   void _initializeNotifications() {
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('app_icon');

//     const InitializationSettings initializationSettings =
//         InitializationSettings(
//       android: initializationSettingsAndroid,
//     );
//     flutterLocalNotificationsPlugin.initialize(initializationSettings);
//   }


// }


    
