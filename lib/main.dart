import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:provider/provider.dart';

import 'new_event.dart';
import 'event.dart';
import 'storage.dart';

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = getValue("theme") == "light" ? .light : .dark;
  ThemeMode get mode => _mode;
  void toggle(bool dark) {
    _mode = dark ? .dark : .light;
    notifyListeners();
    setValue("theme", _mode == .light ? "light" : "dark");
  }
}

void main() async {
  await start();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ThemeNotifier>();
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      themeMode: notifier.mode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: .fromSeed(seedColor: Colors.lightBlue),
      ),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const new({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final CalendarController _controller = CalendarController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final Event events = Event();

  @override
  void initState() {
    _controller.view = CalendarView.month;
    (getValue("events") as Map).forEach((key, value) {
      if (value != null) {
        events.addEvent(
          Appointment(
            startTime: DateTime.parse(value["start"]),
            endTime: DateTime.parse(value["end"]),
            subject: value["title"],
            notes: value["description"],
            color: Color(value["color"]),
            id: int.parse(key)
          ),
        );
      } else {
        events.addEvent(null);
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          "Calendar",
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          Switch(
            value: context.read<ThemeNotifier>().mode == .dark,
            onChanged: (value) => context.read<ThemeNotifier>().toggle(value),
          ),
          IconButton(
            onPressed: () {
              _controller.displayDate = DateTime.now();
            },
            icon: const Icon(Icons.today),
          ),
          IconButton(
            onPressed: () => setState(() {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NewEvent(events: events),
                ),
              );
            }),
            icon: const Icon(Icons.add),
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
          children: [
            SizedBox(height: 20),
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
                  child: const Text("Day"),
                ),
              ),
            ),
            SizedBox(height: 10),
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
                  child: const Text("Week"),
                ),
              ),
            ),
            SizedBox(height: 10),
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
                  child: const Text("Month"),
                ),
              ),
            ),
          ],
        ),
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
        onTap: (CalendarTapDetails details) {
          if (details.targetElement != CalendarElement.appointment) return;
          Appointment appointment = details.appointments![0];
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewEvent(events: events, toChange: appointment),
            ),
          );
        },
      ),
    );
  }
}
