import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

const Map<String, dynamic> data = {
  "settings.theme": false, 
  "events": {}, 
  "categories": {}, 
  "settings.showDayViewForMorePrecision": true,
  "settings.24HoursMode": true,
  "settings.seedColor": 4280391411,
  "settings.localeCode": null,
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
  int count = 0;
  for (Map<String, dynamic> item in getValue("events").values) {
    count += item["rCount"] as int? ?? 0;
  }
  return DateTime.now().millisecondsSinceEpoch ~/ 1000 + count * 4;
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

Future<void> exportEvents() async {
  Map events = getValue("events");
  Map categories = getValue("categories");
  String datas = jsonEncode({"00": "Calendar00", "events": events, "categories": categories});
  await FilePicker.saveFile(
    dialogTitle: 'Please select an output export file:',
    fileName: 'export.json',
    bytes: Uint8List.fromList(utf8.encode(datas)),
    initialDirectory: (await getDownloadsDirectory())?.path
  );
}

Future<Map?> importEvents() async {
  PlatformFile? file = await FilePicker.pickFile(
    type: .custom,
    allowedExtensions: ["json"]
  );
  if (file == null) return null;
  
  Map<String, dynamic> content = jsonDecode(await File(file.path!).readAsString());
  if (content.remove("00") != "Calendar00") return null;
  for (MapEntry entry in content["events"].entries) {
    save("events", entry.value, int.parse(entry.key));
  }
  for (MapEntry entry in content["categories"].entries) {
    save("categories", entry.value, int.parse(entry.key));
  }
  
  return content;
}