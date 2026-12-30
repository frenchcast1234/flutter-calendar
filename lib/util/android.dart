import 'package:flutter_local_notifications/flutter_local_notifications.dart';

AndroidNotificationDetails getAndroidDetails() => AndroidNotificationDetails(
  "0e9f2cdc", 
  "Event notification channel",
  channelDescription: "Event description",
  importance: Importance.high,
);

Future<FlutterLocalNotificationsPlugin> initAndroid() async {
  FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  InitializationSettings settings = InitializationSettings(
    android: AndroidInitializationSettings("@mipmap/ic_launcher"),
    linux: LinuxInitializationSettings(defaultActionName: "Notification test")
  );
  AndroidNotificationChannel channel = AndroidNotificationChannel(
    "0e9f2cdc",
    "Events notifications channel",
    description: "Event description",
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );
  await plugin.initialize(settings: settings);
  await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
  AndroidFlutterLocalNotificationsPlugin? android = plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await android?.requestNotificationsPermission();
  await android?.requestExactAlarmsPermission();

  return plugin;
}