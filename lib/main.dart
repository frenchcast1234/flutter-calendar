import 'package:material_ui/material_ui.dart';
import 'package:infinite_calendar_view/infinite_calendar_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.lightBlue)),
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
  final EventsController controller = EventsController();
  int currentViewIndex = 0;

  final List keys = [
    GlobalKey<EventsMonthsState>(),
    GlobalKey<EventsPlannerState>(),
  ];
  late List<Widget> views = [
    EventsMonths(
      key: keys[0],
      controller: controller,
      maxNextMonth: 120,
      maxPreviousMonth: 120,
      weekParam: WeekParam(startOfWeekDay: 1),
    ),
    EventsPlanner(
      key: keys[1], 
      controller: controller, 
      daysShowed: 3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          "Calendar",
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(
            onPressed: () {
              keys[currentViewIndex].currentState?.jumpToDate(DateTime.now());
            },
            icon: const Icon(Icons.today),
          ),
          IconButton(
            onPressed: () => setState(() {
              currentViewIndex = (currentViewIndex + 1) % views.length;
            }),
            icon: const Icon(Icons.map),
          ),
        ],
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
      drawer: Drawer(width: MediaQuery.of(context).size.width * 0.9),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          final event = Event(
            startTime: DateTime.now(),
            endTime: DateTime.now(),
            title: "Event1",
          );

          controller.updateCalendarData((calendarData) {
            calendarData.addEvents([event]);
          });
        },
      ),
      body: views[currentViewIndex],
    );
  }
}
