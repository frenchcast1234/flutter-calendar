import 'package:calendar/categories.dart';
import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart';
import 'package:calendar/new_event.dart';
import 'package:calendar/event.dart';
import 'package:calendar/storage.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart';

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = !getValue("settings.theme") ? .light : .dark;
  ThemeMode get mode => _mode;
  void setMode(bool dark) {
    _mode = dark ? .dark : .light;
    notifyListeners();
    setValue("settings.theme", _mode == .dark);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  initializeTimeZones();
  TimezoneInfo name = await FlutterTimezone.getLocalTimezone();
  Location location = getLocation(name.identifier);
  setLocalLocation(location);
  
  await start();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: MyApp(plugin: plugin, location: location),
    ),
  );
}

class MyApp extends StatefulWidget {
  final FlutterLocalNotificationsPlugin plugin;
  final Location location;
  static final ValueNotifier<Color> seedColor = ValueNotifier(Color(getValue("settings.seedColor")));
  static final ValueNotifier<String?> localeCode = ValueNotifier(getValue("settings.localeCode"));
  const MyApp({super.key, required this.plugin, required this.location});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([MyApp.seedColor, MyApp.localeCode]), 
      builder: (context, _) {
        ColorScheme lightColorScheme = .fromSeed(seedColor: MyApp.seedColor.value);
        ColorScheme darkColorScheme = .fromSeed(seedColor: MyApp.seedColor.value, brightness: Brightness.dark);
        
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.app_title,
          locale: MyApp.localeCode.value == null 
              ? null
              : Locale(MyApp.localeCode.value!),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            DefaultMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          themeMode: context.watch<ThemeNotifier>().mode,
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: lightColorScheme,
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                foregroundColor: lightColorScheme.onPrimary,
              )
            ),
            switchTheme: SwitchThemeData(
              trackColor: WidgetStatePropertyAll<Color>(lightColorScheme.primary),
              thumbColor: WidgetStatePropertyAll<Color>(lightColorScheme.onPrimary),
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: darkColorScheme,
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkColorScheme.primary,
                foregroundColor: darkColorScheme.onPrimary,
              )
            ),
            switchTheme: SwitchThemeData(
              trackColor: WidgetStatePropertyAll<Color>(darkColorScheme.primary),
              thumbColor: WidgetStatePropertyAll<Color>(darkColorScheme.onPrimary),
            ),
          ),
          builder: (context, child) => MaterialUiCompatibilityBridge(
            child: SafeArea(
              top: false,
              bottom: true,
              child: child!,
            )
          ),
          home: MainPage(plugin: widget.plugin, location: widget.location),
        );
      }
    );
  }
}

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
  final Event events = Event();
  late final AppLocalizations l10n = AppLocalizations.of(context)!;

  @override
  void initState() {
    _controller.view = CalendarView.month;
    _controller.displayDate = DateTime.now();
    _controller2.displayDate = DateTime.now();
    (getValue("events") as Map).forEach((key, value) async {
      events.addEvent(
        Appointment(
          startTime: DateTime.parse(value["start"]),
          endTime: DateTime.parse(value["end"]),
          subject: value["title"],
          notes: value["description"],
          color: Color(value["color"] ?? getCategories()[value["category"].toString()]["color"]),
          id: int.parse(key),
          resourceIds: [
            if (value["category"] != null) value["category"] else "null",
            value["rrule"] ?? "null",
            value["before"] ?? "null",
          ],
          isAllDay: value["allDay"],
          location: value["location"],
          recurrenceRule: value["rrule"] == null ? null : parseRRULE(value["rrule"])
        ),
      );
    });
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
            builder: (context) => AlertDialog(
              title: Text("${details.date?.day}/${details.date?.month}/${details.date?.year}"),
              insetPadding: EdgeInsets.all(defaultTargetPlatform == TargetPlatform.android ? 25 : 50),
              content: SizedBox(
                height: MediaQuery.of(context).size.height - (defaultTargetPlatform == TargetPlatform.android ? 50 : 100),
                width: MediaQuery.of(context).size.width - (defaultTargetPlatform == TargetPlatform.android ? 50 : 100),
                child: SfCalendar(
                  dataSource: events,
                  timeSlotViewSettings: TimeSlotViewSettings(
                    timeFormat: getValue("settings.24HoursMode") ? "HH:mm" : "h a"
                  ),
                  view: CalendarView.day,
                  initialDisplayDate: details.date,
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
                            events: events, 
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
                            events: events, 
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
            ) 
          );
        },
      ),
    );
  }
}
