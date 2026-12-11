import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

import 'event.dart';
import 'storage.dart';

class NewEvent extends StatefulWidget {
  final Event events;
  const NewEvent({super.key, required this.events});

  @override
  State<NewEvent> createState() => _NewEventState();
}

class _NewEventState extends State<NewEvent> {
  final GlobalKey<FormState> key = GlobalKey<FormState>();
  DateTime? start = DateTime.now();
  DateTime? end = DateTime.now().add(Duration(hours: 1));
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String toStringDate(DateTime? date) {
    if (date == null) return "error";
    return "${date.hour}:${date.minute} ${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "New event",
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: key,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a name.";
                  }
                  return null;
                },
                decoration: const InputDecoration(labelText: "Event name"),
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: () async {
                    start = await showOmniDateTimePicker(
                      context: context,
                      isShowSeconds: false,
                      initialDate: DateTime.now(),
                      is24HourMode: true,
                      title: const Text("Select a start date & time"),
                    );
                  },
                  child: Text("Start : ${toStringDate(start)}"),
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: () async {
                    end = await showOmniDateTimePicker(
                      context: context,
                      isShowSeconds: false,
                      initialDate: DateTime.now(),
                      is24HourMode: true,
                      title: const Text("Select an end date & time"),
                    );
                  },
                  child: Text("End : ${toStringDate(end)}"),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      widget.events.addEvent(
                        Appointment(
                          startTime: start!,
                          endTime: end!,
                          subject: _titleController.text,
                          notes: _descController.text,
                        ),
                      );
                      saveEvent({
                        "title": _titleController.text,
                        "description": _descController.text,
                        "start": start.toString(),
                        "end": end.toString(),
                      });
                      Navigator.pop(context);
                    },
                    child: const Text("Submit"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
