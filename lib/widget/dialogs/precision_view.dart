import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:timezone/timezone.dart';

import 'package:calendar/model/events_manager.dart';
import 'package:calendar/pages/new_event.dart';
import 'package:calendar/util/storage.dart';

class PrecisionDialog extends StatefulWidget {
  final CalendarTapDetails details;
  final Location location;
  final FlutterLocalNotificationsPlugin plugin;
  final EventsManager events;
  const new({
    super.key,
    required this.details,
    required this.location,
    required this.plugin,
    required this.events,
  });

  @override
  State<PrecisionDialog> createState() => _PrecisionDialogState();
}

class _PrecisionDialogState extends State<PrecisionDialog> {
  final CalendarController _controller2 = CalendarController();

  @override
  void initState() {
    _controller2.displayDate = widget.details.date?.add(Duration(hours: DateTime.now().hour, minutes: DateTime.now().minute));
    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("${widget.details.date?.day}/${widget.details.date?.month}/${widget.details.date?.year}"),
      insetPadding: EdgeInsets.all(defaultTargetPlatform == TargetPlatform.android ? 25 : 50),
      content: SizedBox(
        height: MediaQuery.of(context).size.height - (defaultTargetPlatform == TargetPlatform.android ? 50 : 100),
        width: MediaQuery.of(context).size.width - (defaultTargetPlatform == TargetPlatform.android ? 50 : 100),
        child: SfCalendar(
          dataSource: widget.events,
          timeSlotViewSettings: TimeSlotViewSettings(
            timeFormat: getValue("settings.24HoursMode") ? "HH:mm" : "h a"
          ),
          view: CalendarView.day,
          initialDisplayDate: widget.details.date,
          firstDayOfWeek: 1,
          viewNavigationMode: .none,
          headerHeight: 0,
          controller: _controller2,
          onTap: (details) {
            if (details.targetElement == CalendarElement.appointment) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (builder) => NewEvent(
                    events: widget.events, 
                    toChange: details.appointments![0], 
                    plugin: widget.plugin, 
                    location: widget.location
                  )
                )
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (builder) => NewEvent(
                    events: widget.events, 
                    newStartTime: details.date, 
                    location: widget.location, 
                    plugin: widget.plugin
                  ),
                )
              );
            }
          },
        ),
      )
    );
  }
}