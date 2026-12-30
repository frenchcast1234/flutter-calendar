import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:timezone/timezone.dart';

import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/model/events_manager.dart';
import 'package:calendar/pages/categories.dart';
import 'package:calendar/pages/new_event.dart';
import 'package:calendar/pages/settings.dart';
import 'package:calendar/util/storage.dart';
import 'package:calendar/widget/dialogs/precision_view.dart';

class MainPage extends StatefulWidget {
  final FlutterLocalNotificationsPlugin plugin;
  final Location location;
  const new({super.key, required this.plugin, required this.location});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final CalendarController _controller = CalendarController();
  final CalendarController _controller2 = CalendarController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final EventsManager events = EventsManager(plugin: widget.plugin, location: widget.location);

  @override
  void initState() {
    _controller.view = CalendarView.month;
    _controller.displayDate = DateTime.now();
    _controller2.displayDate = DateTime.now();
    initEvents(events);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _controller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          l10n.app_title,
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(
            onPressed: () {
              _controller.displayDate = DateTime.now();
            },
            icon: const Icon(Icons.today),
            tooltip: l10n.main_tooltip1,
          ),
          IconButton(
            onPressed: () => setState(() {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NewEvent(
                    events: events, 
                    plugin: widget.plugin,
                    location: widget.location, 
                    newStartTime: getValue("settings.showDayViewForMorePrecision") ? null : _controller.selectedDate?.add(Duration(hours: DateTime.now().hour, minutes: DateTime.now().minute)) ?? DateTime.now()
                  ),
                ),
              );
            }),
            icon: const Icon(Icons.add),
            tooltip: l10n.main_tooltip2,
          ),
          SizedBox(width: 8),
        ],
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
      drawer: Drawer(
        width: (MediaQuery.of(context).size.width * 0.9).clamp(200, 400),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                if (defaultTargetPlatform == TargetPlatform.android) SizedBox(height: 24),
                SizedBox(height: 8),
                Text(l10n.drawer_change_calendar_view, style: TextStyle(fontSize: 20, fontWeight: .bold)),
                SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      onPressed: () => setState(() {
                        _controller.view = CalendarView.day;
                        _scaffoldKey.currentState!.closeDrawer();
                      }),
                      child: Text(l10n.drawer_day),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      onPressed: () => setState(() {
                        _controller.view = CalendarView.week;
                        _scaffoldKey.currentState!.closeDrawer();
                      }),
                      child: Text(l10n.drawer_week),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      onPressed: () => setState(() {
                        _controller.view = CalendarView.month;
                        _scaffoldKey.currentState!.closeDrawer();
                      }),
                      child: Text(l10n.drawer_month),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Divider(),
              ],
            ),
            Column(
              children: [
                Divider(),
                SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (builder) => CategoriesPage(),
                          )
                        );
                      }, 
                      child: Text(l10n.categories_title)
                    ),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context, 
                          MaterialPageRoute(
                            builder: (builder) => SettingsPage(events: events, plugin: widget.plugin, location: widget.location),
                          )
                        );
                      }, 
                      child: Text(l10n.settings_title)
                    ),
                  ),
                ),
                SizedBox(height: 8)
              ],
            )
          ],
        )
      ),
      body: SfCalendar(
        controller: _controller,
        view: CalendarView.month,
        dataSource: events,
        firstDayOfWeek: 1,
        showWeekNumber: false,
        monthViewSettings: MonthViewSettings(
          showAgenda: false,
          appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
        ),
        headerStyle: CalendarHeaderStyle(
          backgroundColor: Theme.of(context).colorScheme.surface
        ),
        timeSlotViewSettings: TimeSlotViewSettings(
          timeFormat: getValue("settings.24HoursMode") ? "HH:mm" : "h a"
        ),
        onTap: (CalendarTapDetails details) async {
          if (!getValue("settings.showDayViewForMorePrecision") || _controller.view == CalendarView.day) {
            if (details.targetElement != CalendarElement.appointment) return;
            Appointment appointment = details.appointments![0];
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewEvent(
                  events: events, 
                  plugin: widget.plugin, 
                  toChange: appointment, 
                  location: widget.location
                ),
              ),
            );
            return;
          }
          _controller2.displayDate = details.date;
          await showDialog<void>(
            context: context, 
            builder: (context) => PrecisionDialog(
              details: details,
              location: widget.location,
              plugin: widget.plugin,
              events: events,
            )
          );
        },
      ),
    );
  }
}
