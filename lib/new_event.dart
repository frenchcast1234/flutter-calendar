import 'package:calendar/l10n/app_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart';
import 'event.dart';
import 'storage.dart';

String parseRRULE(Map<String, dynamic> event) {  
  String val = "";
  event.forEach((key, value) {
    if (event[key] != null) {
      val += ";${key.toUpperCase()}=$value";
    } 
  });
  if (val.startsWith(";")) val = val.substring(1);
  return val;
}

enum RepeatType {
  count,
  until,
  infinite
}

enum MonthDayType {
  fromBeggining,
  lastDay,
  days
}

class NewEvent extends StatefulWidget {
  final Event events;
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
  late String freq;
  late int interval;
  late int count;
  late DateTime until;
  late RepeatType repeatType;
  late List<String> weekDays;
  late TextEditingController monthDayController;
  late MonthDayType monthDay;
  late String monthDayValue;
  late int month;
  late int setpos;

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
    offset = Duration(
      days: end.day  - start.day,
      hours: end.hour - start.hour,
      minutes: end.minute - start.minute,
    );
    repeat = widget.toChange?.recurrenceRule != null;
    freq = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["freq"] ?? "DAILY";
    interval = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["interval"] ?? 1;
    count = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["count"] ?? 10;
    repeatType = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?.containsKey("count") ?? true
        ? .count 
        : (widget.toChange?.resourceIds?[1] as Map<String, dynamic>).containsKey("until") 
        ? .until 
        : .infinite;
    until = DateTime.tryParse((widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["until"] ?? "") ?? DateTime.now().add(Duration(days: 7));
    month = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["bymonth"] ?? start.month;
    weekDays = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["byday"]?.toString().split(",") ?? [];
    monthDayController = TextEditingController(text: ((widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["bymonthday"] ?? start.day).toString());
    monthDayValue = weekDays.firstOrNull ?? "MO";
    monthDay = monthDayController.text == "-1"
        ? .lastDay
        : freq != "WEEKLY" && weekDays.isNotEmpty
        ? .days
        : .fromBeggining;
    if (monthDay == .lastDay) monthDayController.text = start.day.toString();
    setpos = (widget.toChange?.resourceIds?[1] as Map<String, dynamic>?)?["bysetpos"] ?? (start.day - 1) ~/ 7 + 1;
    if (setpos == -1) setpos = 5;
    super.initState();
  }

  String toStringDate(DateTime? date, {bool onlyDate = false}) {
    if (date == null) return "error";
    if (allDay || onlyDate) {
      return "${date.day}/${date.month}/${date.year}";
    } else if (getValue("settings.24HoursMode")) {
      return "${date.hour}:${date.minute} ${date.day}/${date.month}/${date.year}";
    } else {
      return "${date.hour % 12}:${date.minute} ${date.hour <= 12 ? "AM" : "PM"} ${date.day}/${date.month}/${date.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
  
    return Scaffold(
      appBar: AppBar(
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
                  widget.events.deleteEvent(idToIndex("events", id));
                  remove("events", widget.toChange!.id as int);
                  widget.plugin.cancel(id: widget.toChange!.id as int);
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
                      month = start.month;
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
                SizedBox(height: 16),
                DropdownMenu<Color>(
                  hintText: l10n.pick_a_color,
                  width: double.infinity,
                  initialSelection: color,
                  dropdownMenuEntries: [
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.red).toARGB32()),
                      label: l10n.red,
                      leadingIcon: const Icon(Icons.circle, color: Colors.red)
                    ),
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.green).toARGB32()),
                      label: l10n.green,
                      leadingIcon: const Icon(Icons.circle, color: Colors.green)
                    ),
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.blue).toARGB32()),
                      label: l10n.blue,
                      leadingIcon: const Icon(Icons.circle, color: Colors.blue)
                    ),
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.orange).toARGB32()),
                      label: l10n.orange,
                      leadingIcon: const Icon(Icons.circle, color: Colors.orange)
                    ),
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.yellow).toARGB32()),
                      label: l10n.yellow,
                      leadingIcon: const Icon(Icons.circle, color: Colors.yellow)
                    ),
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.purple).toARGB32()),
                      label: l10n.purple,
                      leadingIcon: const Icon(Icons.circle, color: Colors.purple)
                    ),
                    DropdownMenuEntry<Color>(
                      value: Color((Colors.pink).toARGB32()),
                      label: l10n.pink,
                      leadingIcon: const Icon(Icons.circle, color: Colors.pink)
                    ),
                  ],
                  onSelected: (value) => setState(() {
                    color = Color((value ?? Colors.blue).toARGB32());
                  }),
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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16)
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.new_event_frequence),
                            DropdownMenu<String?>(
                              initialSelection: freq,
                              width: double.infinity,
                              dropdownMenuEntries: [
                                DropdownMenuEntry(
                                  value: "DAILY", 
                                  label: l10n.new_event_daily
                                ),
                                DropdownMenuEntry(
                                  value: "WEEKLY", 
                                  label: l10n.new_event_weekly
                                ),
                                DropdownMenuEntry(
                                  value: "MONTHLY", 
                                  label: l10n.new_event_monthly
                                ),
                                DropdownMenuEntry(
                                  value: "YEARLY", 
                                  label: l10n.new_event_yearly
                                ),
                              ],
                              onSelected: (value) => setState(() => freq = value ?? freq),
                            ),
                            if (freq == "WEEKLY") ...[
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  ChoiceChip(
                                    label: Text(l10n.monday), 
                                    selected: weekDays.contains("MO"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("MO")) {
                                        weekDays.remove("MO");
                                      } else {
                                        weekDays.add("MO");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.tuesday), 
                                    selected: weekDays.contains("TU"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("TU")) {
                                        weekDays.remove("TU");
                                      } else {
                                        weekDays.add("TU");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.wednesday), 
                                    selected: weekDays.contains("WE"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("WE")) {
                                        weekDays.remove("WE");
                                      } else {
                                        weekDays.add("WE");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.thursday), 
                                    selected: weekDays.contains("TH"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("TH")) {
                                        weekDays.remove("TH");
                                      } else {
                                        weekDays.add("TH");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.friday), 
                                    selected: weekDays.contains("FR"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("FR")) {
                                        weekDays.remove("FR");
                                      } else {
                                        weekDays.add("FR");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.saturday), 
                                    selected: weekDays.contains("SA"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("SA")) {
                                        weekDays.remove("SA");
                                      } else {
                                        weekDays.add("SA");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.sunday), 
                                    selected: weekDays.contains("SU"),
                                    onSelected: (_) => setState(() {
                                      if (weekDays.contains("SU")) {
                                        weekDays.remove("SU");
                                      } else {
                                        weekDays.add("SU");
                                      }
                                    }),
                                    selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    side: BorderSide(
                                      color: Theme.of(context).colorScheme.scrim
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (freq == "MONTHLY" || freq == "YEARLY") ...[                              
                              SizedBox(height: 8),
                              RadioGroup<MonthDayType>(
                                groupValue: monthDay,
                                onChanged: (value) => setState(() => monthDay = value ?? monthDay), 
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: Radio<MonthDayType>(value: .fromBeggining),
                                      title: TextFormField(
                                        controller: monthDayController,
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        validator: (_) {
                                          if (monthDayController.text.isEmpty) {
                                            return l10n.new_event_validator2;
                                          }
                                          return null;
                                        },
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          TextInputFormatter.withFunction((oldValue, newValue) {
                                            if (int.tryParse(newValue.text) == null) return newValue;
                                            String text = int.parse(
                                              newValue.text
                                            ).clamp(
                                              1, 
                                              DateUtils.getDaysInMonth(start.year, start.month)
                                            ).toString();
                                            return TextEditingValue(
                                              text: text,
                                              selection: TextSelection.collapsed(offset: text.length)
                                            );
                                          })
                                        ],
                                        selectAllOnFocus: false,
                                        decoration: InputDecoration(label: Text(l10n.new_event_month_day)),
                                      ),
                                    ),
                                    ListTile(
                                      leading: Radio<MonthDayType>(value: .lastDay),
                                      title: Text(l10n.new_event_last_day)
                                    ),
                                    ListTile(
                                      leading: Radio<MonthDayType>(value: .days),
                                      title: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            children: List.generate(7, (index) {
                                              Map<String, String> days = {
                                                l10n.monday: "MO",
                                                l10n.tuesday: "TU",
                                                l10n.wednesday: "WE",
                                                l10n.thursday: "TH",
                                                l10n.friday: "FR",
                                                l10n.saturday: "SA",
                                                l10n.sunday: "SU",
                                              };
                                              return ChoiceChip(
                                                label: Text(days.keys.toList()[index]),
                                                selected: monthDayValue == days.values.toList()[index],
                                                onSelected: (_) => setState(() {
                                                  monthDayValue = days.values.toList()[index];
                                                  monthDay = .days;
                                                }),
                                                selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                                backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                                side: BorderSide(
                                                  color: Theme.of(context).colorScheme.scrim
                                                ),
                                              );
                                            }),
                                          ),
                                          SizedBox(height: 8),
                                          Row(
                                            children: [
                                              SizedBox(
                                                width: 150,
                                                child: Text(setpos < 5 ? l10n.new_event_position(setpos) : l10n.new_event_last_of_the_month),
                                              ),
                                              Expanded(
                                                child: Slider(
                                                  value: setpos.toDouble(), 
                                                  min: 1,
                                                  max: 5,
                                                  divisions: 4,
                                                  onChanged: (double value) => setState(() => setpos = value.round()),
                                                ),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                )
                              ),
                            ],
                            if (freq == "YEARLY") ...[
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: List.generate(12, (index) => ChoiceChip(
                                  label: Text([
                                    l10n.january,
                                    l10n.february,
                                    l10n.march,
                                    l10n.april,
                                    l10n.may,
                                    l10n.june,
                                    l10n.july,
                                    l10n.august,
                                    l10n.september,
                                    l10n.october,
                                    l10n.november,
                                    l10n.december,
                                  ][index]),
                                  selected: month == index + 1,
                                  onSelected: (_) => setState(() => month = index + 1),
                                  selectedColor: Theme.of(context).colorScheme.inversePrimary,
                                  backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                  side: BorderSide(
                                    color: Theme.of(context).colorScheme.scrim
                                  ),
                                )),
                              )
                            ],
                            SizedBox(height: 8),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  onPressed: () => setState(() => interval = (interval - 1).clamp(1, 365)), 
                                  icon: const Icon(Icons.remove)
                                ),
                                Text(l10n.new_event_interval(interval.toString())),
                                IconButton(
                                  onPressed: () => setState(() => interval = (interval + 1).clamp(1, 9999)), 
                                  icon: const Icon(Icons.add)
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            RadioGroup<RepeatType>(
                              groupValue: repeatType,
                              onChanged: (RepeatType? value) => setState(() => repeatType = value ?? repeatType), 
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: Radio<RepeatType>(value: .count),
                                    title: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        IconButton(
                                          onPressed: () => setState(() => count = (count - 1).clamp(2, 9999)), 
                                          icon: const Icon(Icons.remove)
                                        ),
                                        Text(l10n.new_event_count(count.toString())),
                                        IconButton(
                                          onPressed: () => setState(() => count = (count + 1).clamp(2, 9999)), 
                                          icon: const Icon(Icons.add)
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  ListTile(
                                    leading: Radio<RepeatType>(value: .until),
                                    title: SizedBox(
                                      width: double.infinity,
                                      height: 40,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          DateTime? picked = await showOmniDateTimePicker(
                                            context: context,
                                            isShowSeconds: false,
                                            initialDate: until,
                                            title: Text(l10n.new_event_until_title),
                                            type: .date,
                                          );
                                          if (picked == null || picked.isBefore(DateTime.now())) return;
                                          setState(() {
                                            until = picked;
                                            repeatType = .until;
                                          });
                                        }, 
                                        child: Text(l10n.new_event_until(toStringDate(until, onlyDate: true)))
                                      ),
                                    )
                                  ),
                                  SizedBox(height: 8),
                                  ListTile(
                                    leading: Radio<RepeatType>(value: .infinite),
                                    title: Text(l10n.new_event_never_end)
                                  )
                                ],
                              )
                            )
                          ],
                        ),
                      )
                    ]
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: ElevatedButton(
                      onPressed: () async {
                        NotificationDetails details = const NotificationDetails(
                          android: AndroidNotificationDetails(
                            "0e9f2cdc", 
                            "Event notification channel",
                            channelDescription: "Event description",
                            importance: Importance.high,
                          ),
                          linux: LinuxNotificationDetails()
                        );
                        if (_titleController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.new_event_snackbar4)
                            )
                          );
                          return;
                        }
                        Map<String, dynamic> rrule = repeat ? {
                          "freq": freq,
                          "interval": interval,
                        } : {};
                        if (repeat) {
                          if (repeatType == .count) {
                            rrule["count"] = count;
                          } else if (repeatType == .until) {
                            rrule["until"] = "${until.year}${until.month.toString().padLeft(2, "0")}${until.day.toString().padLeft(2, "0")}";
                          }
                          if (freq == "WEEKLY") {
                            if (weekDays.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.new_event_snackbar2)
                                )
                              );
                              return;
                            }
                            rrule["byday"] = weekDays.join(",");
                          } else if (freq == "MONTHLY" || freq == "YEARLY") {
                            if (monthDay == .fromBeggining) {
                              if ((int.tryParse(monthDayController.text) ?? 0) < 1) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.new_event_snackbar3)
                                  ),
                                );
                                return;
                              }
                              rrule["bymonthday"] = int.parse(monthDayController.text);
                            } else if (monthDay == .lastDay) {
                              rrule["bymonthday"] = -1;
                            } else {
                              rrule["byday"] = monthDayValue;
                              rrule["bysetpos"] = setpos == 5 ? -1 : setpos;
                            }
                          }
                          if (freq == "YEARLY") {
                            rrule["bymonth"] = month;
                            if (monthDay == .fromBeggining) {
                              rrule["bymonthday"] = start.day.clamp(1, DateUtils.getDaysInMonth(2026, month));
                            }
                          }
                        }
                        if (widget.toChange?.id == null) {
                          widget.events.addEvent(
                            Appointment(
                              startTime: start,
                              endTime: end,
                              subject: _titleController.text,
                              notes: _descController.text,
                              color: color,
                              id: id,
                              resourceIds: [
                                if (categoryId != "null" && categoryId != null) categoryId! else "null",
                                rrule,
                              ],
                              isAllDay: allDay,
                              location: _locationController.text,
                              recurrenceRule: repeat ? parseRRULE(rrule): null,
                            ),
                          );
                        } else {
                          widget.events.changeEvent(
                            idToIndex("events", id),
                            Appointment(
                              startTime: start,
                              endTime: end,
                              subject: _titleController.text,
                              notes: _descController.text,
                              color: color,
                              id: id,
                              resourceIds: [
                                if (categoryId != "null" && categoryId != null) categoryId! else "null",
                                rrule,
                              ],
                              isAllDay: allDay,
                              location: _locationController.text,
                              recurrenceRule: repeat ? parseRRULE(rrule): null,
                            ),
                          );
                        }
                        save("events", {
                          "title": _titleController.text,
                          "description": _descController.text,
                          "start": start.toString(),
                          "end": end.toString(),
                          "color": color.toARGB32(),
                          "category": categoryId,
                          "allDay": allDay,
                          "location": _locationController.text,
                          if (repeat) "rrule": rrule
                        }, id);
                        
                        if (
                          (allDay ? DateTime(start.year, start.month, start.day, 0, 0) : start).isAfter(DateTime.now()) 
                          && defaultTargetPlatform == TargetPlatform.android
                        ) {
                          await widget.plugin.zonedSchedule(
                            id: id,
                            title: _titleController.text,
                            body: _descController.text,
                            scheduledDate: TZDateTime.from(allDay ? DateTime(start.year, start.month, start.day, 0, 0) : start, widget.location), 
                            notificationDetails: details, 
                            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle
                          );
                        }
  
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
