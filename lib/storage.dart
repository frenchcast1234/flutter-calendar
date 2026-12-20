import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Map<String, dynamic> data = {
  "settings.theme": false, 
  "events": {}, 
  "categories": {}, 
  "settings.showDayViewForMorePrecision": true,
  "settings.24HoursMode": true,
  "settings.seedColor": 4280391411,
};
late SharedPreferences prefs;

Future<void> start() async {
  prefs = await SharedPreferences.getInstance();
  Map tmp = jsonDecode(prefs.getString("data") ?? "{}");
  data.forEach((key, value) {
    if (!tmp.containsKey(key)) {
      tmp[key] = value;
    }
  });
  prefs.setString("data", jsonEncode(tmp));
}

dynamic getValue(String key) {
  return jsonDecode(prefs.getString("data")!)[key];
}

void setValue(String key, dynamic value) {
  dynamic tmp = jsonDecode(prefs.getString("data")!);
  tmp[key] = value;
  prefs.setString("data", jsonEncode(tmp));
}

void save(String key, Map event, int? id) {
  Map tmp = jsonDecode(prefs.getString("data")!);
  tmp[key][(id ?? newId()).toString()] = event;
  prefs.setString("data", jsonEncode(tmp));
}

int newId() {
  return DateTime.now().millisecondsSinceEpoch ~/ 1000;
}

int idToIndex(String key, int id) {
  return getValue(key).keys.toList().indexOf(id.toString());
}

void remove(String key, int id) {
  Map tmp = jsonDecode(prefs.getString("data")!);
  (tmp[key] as Map).remove(id.toString());
  prefs.setString("data", jsonEncode(tmp));
}

void resetData() {
  prefs.setString("data", jsonEncode(data));
}

Map getCategories() {
  return getValue("categories") as Map? ?? {};
}