import 'package:syncfusion_flutter_calendar/calendar.dart';

class Event extends CalendarDataSource {
  Event() {
    appointments = <Appointment>[];
  }

  void addEvent(Appointment appointment) {
    appointments!.add(appointment);
    notifyListeners(CalendarDataSourceAction.add, <Appointment>[appointment]);
  }
}
