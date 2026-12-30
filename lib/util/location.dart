import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart';
import 'package:timezone/timezone.dart';

Future<Location> initLocation() async {
  initializeTimeZones();
  TimezoneInfo name = await FlutterTimezone.getLocalTimezone();
  Location location = getLocation(name.identifier);
  setLocalLocation(location);

  return location;
}