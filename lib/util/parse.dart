import 'package:calendar/util/storage.dart';

String parseRRULE(Map<String, dynamic> event) {  
  String val = "";
  event.forEach((key, value) {
    if (event[key] != null) {
      val += ";${key.toUpperCase()}=$value";
    } 
  });
  if (val.startsWith(";")) val = val.substring(1);
  return val;
}

String toStringDate(DateTime? date, {bool onlyDate = false, bool onlyTime = false}) {
  if (date == null) return "error";
  if (onlyDate) {
    return "${date.day.toString().padLeft(2, "0")}/${date.month.toString().padLeft(2, "0")}/${date.year}";
  } else if (getValue("settings.24HoursMode")) {
    return "${date.hour.toString().padLeft(2, "0")}:${date.minute.toString().padLeft(2, "0")} ${date.day.toString().padLeft(2, "0")}/${date.month.toString().padLeft(2, "0")}/${date.year}";
  } else {
    return "${(date.hour % 12).toString().padLeft(2, "0")}:${date.minute.toString().padLeft(2, "0")} ${date.hour <= 12 ? "AM" : "PM"} ${date.day.toString().padLeft(2, "0")}/${date.month.toString().padLeft(2, "0")}/${date.year}";
  }
}

Duration parseDuration(String input) {
  List parts = input.split(":");
  return Duration(
    hours: int.parse(parts[0]),
    minutes: int.parse(parts[1]),
  );
} 