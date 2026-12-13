import 'package:syncfusion_flutter_calendar/calendar.dart';

class Event extends CalendarDataSource {
  Event() {
    appointments = <Appointment?>[];
  }

  void addEvent(Appointment? appointment) {
    appointments!.add(appointment);
    if (appointment == null) return;
    notifyListeners(CalendarDataSourceAction.add, <Appointment>[appointment]);
  }

  void changeEvent(int index, Appointment appointment) {
    if (index >= appointments!.length) return;
    appointments![index] = appointment;
    notifyListeners(CalendarDataSourceAction.reset, appointments!);
  }

  void deleteEvent(int index) {
    if (index >= appointments!.length) {
      return;
    }
    notifyListeners(CalendarDataSourceAction.remove, <Appointment>[appointments![index]]);
    appointments!.removeAt(index);
  }

  void deleteAllElements() {
    notifyListeners(CalendarDataSourceAction.remove, appointments!);
    appointments = [];
  }
}
