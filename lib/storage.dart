import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const Map<String, dynamic> data = {"theme": "light", "events": {}};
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

void saveEvent(Map event, int? id) {
  Map tmp = jsonDecode(prefs.getString("data")!);
  tmp["events"][(id ?? newEventId()).toString()] = event;
  prefs.setString("data", jsonEncode(tmp));
}

int newEventId() {
  return DateTime.now().millisecondsSinceEpoch;
}

int idToIndex(int id) {
  return getValue("events").keys.toList().indexOf(id.toString());
}

void removeEvent(int id) {
  Map tmp = jsonDecode(prefs.getString("data")!);
  (tmp["events"] as Map).remove(id.toString());
  prefs.setString("data", jsonEncode(tmp));
}

void resetData() {
  prefs.setString("data", jsonEncode(data));
}