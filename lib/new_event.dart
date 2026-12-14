import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

import 'event.dart';
import 'storage.dart';

class NewEvent extends StatefulWidget {
  final Event events;
  final Appointment? toChange;
  final DateTime? newStartTime;
  const NewEvent({super.key, required this.events, this.newStartTime, this.toChange});

  @override
  State<NewEvent> createState() => _NewEventState();
}

class _NewEventState extends State<NewEvent> {
  final GlobalKey<FormState> key = GlobalKey<FormState>();
  late DateTime? start = widget.toChange?.startTime ?? widget.newStartTime?.add(Duration(hours: DateTime.now().hour, minutes: DateTime.now().minute)) ?? DateTime.now();
  late DateTime? end = widget.toChange?.endTime ?? start?.add(offset) ?? DateTime.now().add(offset);
  late final TextEditingController _titleController = TextEditingController(text: widget.toChange?.subject);
  late final TextEditingController _descController = TextEditingController(text: widget.toChange?.notes);
  late Color color = widget.toChange?.color ?? Colors.blue;
  late final int id = widget.toChange?.id as int? ?? newId();
  late Duration offset = Duration(hours: 1);

  String toStringDate(DateTime? date) {
    if (date == null) return "error";
    return "${date.hour}h${date.minute} ${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    offset = Duration(
      days: end!.day - start!.day,
      hours: end!.hour - start!.hour,
      minutes: end!.minute - start!.minute,
    );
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
                  widget.events.deleteEvent(idToIndex("events", id));
                  remove("events", widget.toChange!.id as int);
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
                    end = start!.add(offset);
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
                    DateTime? newEnd = await showOmniDateTimePicker(
                      context: context,
                      isShowSeconds: false,
                      initialDate: end,
                      is24HourMode: true,
                      title: const Text("Select an end date & time"),
                    );
                    setState(() {
                      if (newEnd!.isBefore(start!)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("New end is before start."),
                          )
                        );
                        return;
                      }
                      end = newEnd;
                      offset = Duration(
                        days: end!.day - start!.day,
                        hours: end!.hour - start!.hour,
                        minutes: end!.minute - start!.minute,
                      );
                    });
                  },
                  child: Text("End : ${toStringDate(end)}"),
                ),
              ),
              SizedBox(height: 8),
              DropdownMenu<Color>(
                hintText: "Select a color",
                width: double.infinity,
                initialSelection: color,
                dropdownMenuEntries: [
                  DropdownMenuEntry<Color>(
                    value: Colors.red,
                    label: "Red",
                    trailingIcon: const Icon(Icons.circle, color: Colors.red)
                  ),
                  DropdownMenuEntry<Color>(
                    value: Colors.green,
                    label: "Green",
                    trailingIcon: const Icon(Icons.circle, color: Colors.green)
                  ),
                  DropdownMenuEntry<Color>(
                    value: Colors.blue,
                    label: "Blue",
                    trailingIcon: const Icon(Icons.circle, color: Colors.blue)
                  ),
                  DropdownMenuEntry<Color>(
                    value: Colors.orange,
                    label: "Orange",
                    trailingIcon: const Icon(Icons.circle, color: Colors.orange)
                  ),
                  DropdownMenuEntry<Color>(
                    value: Colors.yellow,
                    label: "Yellow",
                    trailingIcon: const Icon(Icons.circle, color: Colors.yellow)
                  ),
                  DropdownMenuEntry<Color>(
                    value: Colors.purple,
                    label: "Purple",
                    trailingIcon: const Icon(Icons.circle, color: Colors.purple)
                  ),
                  DropdownMenuEntry<Color>(
                    value: Colors.pink,
                    label: "Pink",
                    trailingIcon: const Icon(Icons.circle, color: Colors.pink)
                  ),
                ],
                onSelected: (value) => setState(() {
                  color = value ?? Colors.blue;
                }),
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
                            color: color,
                            id: id,
                          ),
                        );
                        save("events", {
                          "title": _titleController.text,
                          "description": _descController.text,
                          "start": start.toString(),
                          "end": end.toString(),
                          "color": color.toARGB32(),
                        }, id);
                      } else {
                        widget.events.changeEvent(
                          idToIndex("events", id),
                          Appointment(
                            startTime: start!,
                            endTime: end!,
                            subject: _titleController.text,
                            notes: _descController.text,
                            color: color,
                            id: id,
                          ),
                        );
                        save("events", {
                          "title": _titleController.text,
                          "description": _descController.text,
                          "start": start.toString(),
                          "end": end.toString(),
                          "color": color.toARGB32(),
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
