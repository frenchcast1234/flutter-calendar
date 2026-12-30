import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:timezone/timezone.dart';

import 'package:calendar/model/events_manager.dart';
import 'package:calendar/model/repeat_enum.dart';
import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/util/parse.dart';
import 'package:calendar/util/storage.dart';
import 'package:calendar/widget/repeat.dart';
import 'package:calendar/widget/color_picker_menu.dart';

class NewEvent extends StatefulWidget {
  final EventsManager events;
  final Appointment? toChange;
  final DateTime? newStartTime;
  final Location location;
  final FlutterLocalNotificationsPlugin plugin;
  const NewEvent({super.key, required this.events, required this.location, required this.plugin, this.newStartTime, this.toChange});

  @override
  State<NewEvent> createState() => _NewEventState();
}

class _NewEventState extends State<NewEvent> {
  late GlobalKey<FormState> key;
  late DateTime start;
  late DateTime end;
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _locationController;
  late Color color;
  late int id;
  late Duration offset;
  late String? categoryId;
  late bool allDay;
  late bool repeat;
  late bool remind;
  late Duration before;
  late RemindType beforeType;
  final GlobalKey<RepeatWidgetState> repeatKey = GlobalKey<RepeatWidgetState>();

  @override
  void initState() {
    key = GlobalKey<FormState>();
    start = widget.toChange?.startTime ?? widget.newStartTime ?? DateTime.now();
    end = widget.toChange?.endTime ?? start.add(Duration(hours: 1));
    _titleController = TextEditingController(text: widget.toChange?.subject);
    _descController = TextEditingController(text: widget.toChange?.notes);
    _locationController = TextEditingController(text: widget.toChange?.location);
    color = Color((widget.toChange?.color ?? Colors.blue).toARGB32());
    id = widget.toChange?.id as int? ?? newId();
    categoryId = widget.toChange?.resourceIds?[0] == "null" ? null : widget.toChange?.resourceIds?[0] as String?;
    allDay = widget.toChange?.isAllDay ?? false;
    offset = end.difference(start);
    repeat = widget.toChange?.recurrenceRule != null;
    remind = widget.toChange?.resourceIds?[2] == "null" ? false : true;
    List parts = (widget.toChange?.resourceIds?[2] == "null" 
        ? Duration.zero.toString() 
        : widget.toChange?.resourceIds?[2] as String? ?? Duration.zero.toString()
    ).split(":");
    before = Duration(
      hours: int.parse(parts[parts.length - 3]), 
      minutes: int.parse(parts[parts.length - 2]),
    );
    beforeType = switch (before.inMinutes) {
      0 => .m0,
      1 => .m1,
      5 => .m5,
      15 => .m15,
      30 => .m30,
      60 => .m60,
      1440 => .j1,
      _ => .custom,
    };
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          l10n.new_event_title,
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
                  widget.events.deleteEvent(id);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.new_event_delete_tooltip,
              ),
              SizedBox(width: 8),
            ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: key,
            child: Column(
            mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.new_event_validator1;
                    }
                    return null;
                  },
                  decoration: InputDecoration(labelText: l10n.new_event_name),
                ),
                TextFormField(
                  controller: _descController,
                  decoration: InputDecoration(labelText: l10n.new_event_description),
                ),
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(labelText: l10n.new_event_location),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(l10n.new_event_is_all_day),
                    Switch(
                      value: allDay, 
                      onChanged: (value) => setState(() => allDay = value),
                    )
                  ],
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () async {
                      DateTime? newStart = await showOmniDateTimePicker(
                        context: context,
                        isShowSeconds: false,
                        initialDate: start,
                        is24HourMode: getValue("settings.24HoursMode"),
                        title: Text(l10n.new_event_start_title),
                        type: allDay ? .date : .dateAndTime,
                      );
                      if (newStart == null) return;
                      start = newStart;
                      end = start.add(offset);
                      repeatKey.currentState?.month = start.month;
                      setState(() {});
                    },
                    child: Text(l10n.new_event_start(toStringDate(start))),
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
                        is24HourMode: getValue("settings.24HoursMode"),
                        title: Text(l10n.new_event_end_title),
                        type: allDay ? .date : .dateAndTime,
                      );
                      if (newEnd == null) return;
                      setState(() {
                        if (newEnd.isBefore(start)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.new_event_snackbar1),
                            )
                          );
                          return;
                        }
                        end = newEnd;
                        offset = Duration(
                          days: end.day - start.day,
                          hours: end.hour - start.hour,
                          minutes: end.minute - start.minute,
                        );
                      });
                    },
                    child: Text(l10n.new_event_end(toStringDate(end))),
                  ),
                ),
                if (defaultTargetPlatform == TargetPlatform.android) ...[
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Text(l10n.new_event_remind_title),
                      Switch(
                        value: remind, 
                        onChanged: (value) => setState(() => remind = value)
                      )
                    ],
                  ),
                  if (remind) ...[
                    RadioGroup<RemindType>(
                      onChanged: (value) => setState(() {
                        if (value == null) return;
                        beforeType = value;
                      }), 
                      groupValue: beforeType,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: Radio<RemindType>(value: .m0),
                            title: Text(l10n.new_event_remind0)
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .m1),
                            title: Text(l10n.new_event_remind_minutes(1))
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .m5),
                            title: Text(l10n.new_event_remind_minutes(5))
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .m15),
                            title: Text(l10n.new_event_remind_minutes(15))
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .m30),
                            title: Text(l10n.new_event_remind_minutes(30))
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .m60),
                            title: Text(l10n.new_event_remind_minutes(60))
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .j1),
                            title: Text(l10n.new_event_remind_hours(24))
                          ),
                          ListTile(
                            leading: Radio<RemindType>(value: .custom),
                            title: SizedBox(
                              width: double.infinity,
                              height: 40,
                              child: ElevatedButton(
                                onPressed: () async {
                                  before = await showDurationPicker(
                                    context: context,
                                    initialTime: before,
                                    title: Text(l10n.new_event_remind_title)
                                  ) ?? before;
                                  beforeType = .custom;
                                  setState(() {});
                                },
                                child: Text(l10n.new_event_remind(before.inHours, before.inMinutes % 60)),
                              ),
                            ),
                          )
                        ],
                      )
                    ),
                  ],
                ],
                SizedBox(height: 16),
                ColorPickerMenu(
                  l10n: l10n,
                  initialColor: color,
                  onSelected: (value) => color = Color((value ?? Colors.blue).toARGB32()),
                ),
                SizedBox(height: 8),
                DropdownMenu<String?>(
                  hintText: l10n.category_pick,
                  width: double.infinity,
                  initialSelection: categoryId,
                  dropdownMenuEntries: [
                    DropdownMenuEntry(
                      value: null, 
                      label: l10n.new_event_no_category
                    ),
                    for (String key in getCategories().keys) ...[
                      DropdownMenuEntry(
                        value: key, 
                        label: getCategories()[key]["title"],
                        leadingIcon: Icon(Icons.circle, color: Color(getCategories()[key]["color"]))
                      )
                    ]
                  ],
                  onSelected: (value) => setState(() {
                    if (value == null) return;
                    categoryId = value;
                    color = Color(getCategories()[value]["color"]);
                  }),
                ),
                SizedBox(height: 16),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.new_event_repetition),
                        Switch(
                          value: repeat, 
                          onChanged: (value) => setState(() => repeat = value)
                        )
                      ]
                    ),
                    if (repeat) ...[
                      SizedBox(height: 8),
                      RepeatWidget(
                        key: repeatKey,
                        l10n: l10n,
                        freq: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["freq"] ?? "DAILY",
                        interval: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["interval"] ?? 1,
                        count: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["count"] ?? 10,
                        repeatType: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>? ?? {}).isEmpty 
                            ? .count
                            : (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?.containsKey("count") ?? true
                                ? .count 
                                : (widget.toChange?.resourceIds?[1] as Map<String, dynamic>).containsKey("until") 
                                    ? .until 
                                    : .infinite,
                        until: (DateTime.tryParse((widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["until"] ?? "") ?? DateTime.now().add(Duration(days: 7))).toString(),
                        weekDays: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["byday"]?.toString().split(",") ?? [],
                        month: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["bymonth"] ?? start.month,
                        monthDayControllerInitialValue: ((widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["bymonthday"] ?? start.day).toString(),
                        setpos: (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["bysetpos"] ?? (start.day - 1) ~/ 7 + 1,
                      ),
                    ]
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_titleController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.new_event_snackbar4)
                            )
                          );
                          return;
                        }
                        Map<String, dynamic>? rrule = repeatKey.currentState?.toMap();
                        if (rrule == null && repeat) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.new_event_snackbar5)
                            )
                          );
                          return;
                        } else if (rrule == null && !repeat) {
                          rrule = {};
                        }
                        before = switch (beforeType) {
                          .m0 => Duration.zero,
                          .m1 => Duration(minutes: 1),
                          .m5 => Duration(minutes: 5),
                          .m15 => Duration(minutes: 15),
                          .m30 => Duration(minutes: 30),
                          .m60 => Duration(minutes: 60),
                          .j1 => Duration(days: 1),
                          _ => before
                        };
                        widget.events.changeEvent(
                          id,
                          Appointment(
                            startTime: start,
                            endTime: end,
                            subject: _titleController.text,
                            notes: _descController.text,
                            color: color,
                            id: id,
                            resourceIds: [
                              if (categoryId != "null" && categoryId != null) categoryId! else "null",
                              rrule!,
                              remind ? before.toString() : "null",
                            ],
                            isAllDay: allDay,
                            location: _locationController.text,
                            recurrenceRule: repeat ? parseRRULE(rrule): null,
                          ),
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      },
                      child: Text(l10n.navigation_submit),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      )
    );
  }
}
