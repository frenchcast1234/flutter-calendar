import 'package:syncfusion_flutter_calendar/calendar.dart';

class Event extends CalendarDataSource {
  Event() {
    appointments = <Appointment>[];
  }

  void addEvent(Appointment appointment) {
    appointments!.add(appointment);
    notifyListeners(CalendarDataSourceAction.add, <Appointment>[appointment]);
  }

  void changeEvent(int index, Appointment appointment) {
    if (index >= appointments!.length) return;
    appointments![index] = appointment;
    notifyListeners(CalendarDataSourceAction.reset, appointments!);
  }     
}
