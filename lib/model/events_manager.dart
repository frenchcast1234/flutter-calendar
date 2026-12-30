import 'package:calendar/util/android.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:timezone/timezone.dart';

import 'package:calendar/util/parse.dart';
import 'package:calendar/util/storage.dart';

class EventsManager extends CalendarDataSource {
  final FlutterLocalNotificationsPlugin plugin;
  final Location location;
  EventsManager({
    required this.plugin,
    required this.location,
  }) {
    appointments = <Appointment?>[];
  }

  void changeEvent(int id, Appointment appointment, {bool simple = false}) async {
    int index = appointments!.indexWhere((a) => a.id == id);
    if (index == -1) {
      appointments!.add(appointment);
      notifyListeners(CalendarDataSourceAction.add, [appointment]);
    } else {
      appointments![index] = appointment;
      notifyListeners(CalendarDataSourceAction.reset, appointments!);
    }
    if (simple) return;
    save("events", {
      "title": appointment.subject,
      "description": appointment.notes,
      "start": appointment.startTime.toString(),
      "end": appointment.endTime.toString(),
      "color": appointment.color.toARGB32(),
      "allDay": appointment.isAllDay,
      "location": appointment.location,
      if (appointment.recurrenceRule != null) "rCount": SfCalendar.getRecurrenceDateTimeCollection(appointment.recurrenceRule!, appointment.startTime).length,
      if (appointment.resourceIds?[0] != "null") "category": appointment.resourceIds![0],
      if (appointment.resourceIds?[1] != "null") "rrule": appointment.resourceIds![1],
      if (appointment.resourceIds?[2] != "null") "before": appointment.resourceIds![2],
    }, id);

    if (appointment.resourceIds?[1] == "null") return;
    DateTime time = (
      appointment.isAllDay 
          ? DateUtils.dateOnly(appointment.startTime) 
          : appointment.startTime
    ).subtract(parseDuration(appointment.resourceIds![2] as String? ?? Duration.zero.toString()));
    List<DateTime> recurences = SfCalendar.getRecurrenceDateTimeCollection(parseRRULE(appointment.resourceIds![1] as Map<String, dynamic>), time);
    for (int index = 0; index < recurences.length; index++) {
      DateTime rTime = recurences[index];
      await plugin.cancel(id: id + index);
      if (
        rTime.isAfter(DateTime.now()) 
        && defaultTargetPlatform == TargetPlatform.android
      ) {
        await plugin.zonedSchedule(
          id: id + index,
          title: appointment.subject,
          body: appointment.notes,
          scheduledDate: TZDateTime.from(rTime, location),
          notificationDetails: NotificationDetails(
            android: getAndroidDetails(),
            linux: LinuxNotificationDetails()
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    }
  }

  void deleteEvent(int id) async {
    Appointment appointment = appointments![appointments!.indexWhere((a) => a.id == id)];
    for (
      int index = 0; 
      index < SfCalendar.getRecurrenceDateTimeCollection(
        appointment.recurrenceRule!, 
        appointment.startTime
      ).length;
      index++
    ) {
      print("Canceled: ${id + index}");
      await plugin.cancel(id: id + index);
    }
    notifyListeners(CalendarDataSourceAction.remove, <Appointment>[appointment]);
    appointments!.removeAt(appointments!.indexWhere((a) => a.id == id));
  }

  void deleteAllElements() async {
    notifyListeners(CalendarDataSourceAction.remove, appointments!);
    appointments = [];
    plugin.cancelAll();
    for (MapEntry entry in getValue("events").entries) {
      remove("events", int.parse(entry.key));
    }
  }
}

void initEvents(EventsManager events) {
  for (MapEntry entry in getValue("events").entries) {
    events.changeEvent(
      int.parse(entry.key),
      Appointment(
        startTime: DateTime.parse(entry.value["start"]),
        endTime: DateTime.parse(entry.value["end"]),
        subject: entry.value["title"],
        notes: entry.value["description"],
        color: Color(entry.value["color"] ?? getCategories()[entry.value["category"].toString()]["color"]),
        id: int.parse(entry.key),
        resourceIds: [
          if (entry.value["category"] != null) entry.value["category"] else "null",
          entry.value["rrule"] ?? "null",
          entry.value["before"] ?? "null",
        ],
        isAllDay: entry.value["allDay"],
        location: entry.value["location"],
        recurrenceRule: entry.value["rrule"] == null ? null : parseRRULE(entry.value["rrule"])
      ),
      simple: true
    );
  }
}
