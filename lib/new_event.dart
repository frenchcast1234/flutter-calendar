import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

import 'event.dart';
import 'storage.dart';

class NewEvent extends StatefulWidget {
  final Event events;
  final Appointment? toChange;
  const NewEvent({super.key, required this.events, this.toChange});

  @override
  State<NewEvent> createState() => _NewEventState();
}

class _NewEventState extends State<NewEvent> {
  final GlobalKey<FormState> key = GlobalKey<FormState>();
  late DateTime? start = widget.toChange?.startTime ?? DateTime.now();
  late DateTime? end = widget.toChange?.endTime ?? DateTime.now().add(Duration(hours: 1));
  late final TextEditingController _titleController = TextEditingController(text: widget.toChange?.subject);
  late final TextEditingController _descController = TextEditingController(text: widget.toChange?.notes,);

  String toStringDate(DateTime? date) {
    if (date == null) return "error";
    return "${date.hour}h${date.minute} ${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    print("$start $end ${_titleController.text} ${_descController.text} ${widget.toChange?.id}");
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
        actions: widget.toChange == null
            ? []
            : [
              IconButton(
                onPressed: () {
                  widget.events.deleteEvent(widget.toChange!.id as int);
                  removeEvent(widget.toChange!.id as int);
                  Navigator.pop(context);
                }, 
                icon: const Icon(Icons.delete_outline)
              )
            ],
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
                      initialDate: start,
                      is24HourMode: true,
                      title: const Text("Select a start date & time"),
                    );
                    setState(() {});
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
                      initialDate: end,
                      is24HourMode: true,
                      title: const Text("Select an end date & time"),
                    );
                    setState(() {});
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
                      if (widget.toChange?.id == null) {
                        widget.events.addEvent(
                          Appointment(
                            startTime: start!,
                            endTime: end!,
                            subject: _titleController.text,
                            notes: _descController.text,
                            id: newEventId(),
                          ),
                        );
                        saveEvent({
                          "title": _titleController.text,
                          "description": _descController.text,
                          "start": start.toString(),
                          "end": end.toString(),
                        }, null);
                      } else {
                        widget.events.changeEvent(
                          widget.toChange!.id as int,
                          Appointment(
                            startTime: start!,
                            endTime: end!,
                            subject: _titleController.text,
                            notes: _descController.text,
                            id: widget.toChange!.id as int,
                          ),
                        );
                        saveEvent({
                          "title": _titleController.text,
                          "description": _descController.text,
                          "start": start.toString(),
                          "end": end.toString(),
                        }, widget.toChange!.id as int);
                      }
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
