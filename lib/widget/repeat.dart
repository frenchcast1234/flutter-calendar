import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';

import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/model/repeat_enum.dart';
import 'package:calendar/util/parse.dart';

class RepeatWidget extends StatefulWidget {
  final AppLocalizations l10n;
  final String freq;
  final int interval;
  final int count;
  final String? until;
  final RepeatType repeatType;
  final List<String> weekDays;
  final String monthDayControllerInitialValue;
  final String monthDayValue;
  final int month;
  final int setpos;
  final String? start;
  const new({
    super.key,
    required this.l10n,
    this.freq = "DAILY",
    this.interval = 1,
    this.count = 10,
    this.until,
    this.repeatType = .count,
    this.weekDays = const <String>[],
    this.monthDayControllerInitialValue = "",
    this.monthDayValue = "MO",
    this.month = 1,
    this.setpos = 1,
    this.start,
  });

  @override
  State<RepeatWidget> createState() => RepeatWidgetState();
}

class RepeatWidgetState extends State<RepeatWidget> {
  late String _freq = widget.freq;
  late int _interval = widget.interval;
  late int _count = widget.count;
  late DateTime _until = DateTime.parse(widget.until!);
  late RepeatType _repeatType = widget.repeatType;
  late final List<String> _weekDays = widget.weekDays;
  late final TextEditingController _monthDayController = TextEditingController(text: widget.monthDayControllerInitialValue);
  late MonthDayType _monthDay = _monthDayController.text == "-1"
      ? .lastDay
      : _freq != "WEEKLY" && _weekDays.isNotEmpty
          ? .days
          : .fromBeggining;
  late String _monthDayValue = _weekDays.firstOrNull ?? "MO";
  late int month = widget.month;
  late int _setpos = widget.setpos;
  late final DateTime _start = DateTime.parse(widget.start!);

  Map<String, dynamic>? toMap() {
    Map<String, dynamic> rrule ={
      "freq": _freq,
      "interval": _interval,
    };
    if (_repeatType == .count) {
      rrule["count"] = _count;
    } else if (_repeatType == .until) {
      rrule["until"] = "${_until.year}${_until.month.toString().padLeft(2, "0")}${_until.day.toString().padLeft(2, "0")}";
    }
    if (_freq == "WEEKLY") {
      if (_weekDays.isNotEmpty) {
        rrule["byday"] = _weekDays.join(",");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.l10n.new_event_snackbar2)
          )
        );
        return null;
      }
    } else if (_freq == "MONTHLY" || _freq == "YEARLY") {
      if (_monthDay == .fromBeggining) {
        if ((int.tryParse(_monthDayController.text) ?? 0) >= 1) {
          rrule["bymonthday"] = int.parse(_monthDayController.text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.l10n.new_event_snackbar3)
            ),
          );
          return null;
        }
      } else if (_monthDay == .lastDay) {
        rrule["bymonthday"] = -1;
      } else {
        rrule["byday"] = _monthDayValue;
        rrule["bysetpos"] = _setpos == 5 ? -1 : _setpos;
      }
    }
    if (_freq == "YEARLY") {
      rrule["bymonth"] = month;
      if (_monthDay == .fromBeggining) {
        rrule["bymonthday"] = _start.day.clamp(1, DateUtils.getDaysInMonth(2026, month));
      }
    }

    return rrule;
  }

  @override
  void dispose() {
    _monthDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_monthDay == .lastDay) _monthDayController.text = _start.day.toString();
    if (_setpos == -1) _setpos = 5;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16)
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.l10n.new_event_frequence),
          DropdownMenu<String?>(
            initialSelection: _freq,
            width: double.infinity,
            dropdownMenuEntries: [
              DropdownMenuEntry(
                value: "DAILY",
                label: widget.l10n.new_event_daily
              ),
              DropdownMenuEntry(
                value: "WEEKLY",
                label: widget.l10n.new_event_weekly
              ),
              DropdownMenuEntry(
                value: "MONTHLY",
                label: widget.l10n.new_event_monthly
              ),
              DropdownMenuEntry(
                value: "YEARLY",
                label: widget.l10n.new_event_yearly
              ),
            ],
            onSelected: (value) => setState(() => _freq = value ?? _freq),
          ),
          if (_freq == "WEEKLY") ...[
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: List.generate(7, (index) {
                Map<String, String> days = {
                  widget.l10n.monday: "MO",
                  widget.l10n.tuesday: "TU",
                  widget.l10n.wednesday: "WE",
                  widget.l10n.thursday: "TH",
                  widget.l10n.friday: "FR",
                  widget.l10n.saturday: "SA",
                  widget.l10n.sunday: "SU",
                };
                return ChoiceChip(
                  label: Text(days.keys.toList()[index]),
                  selected: _weekDays.contains(days.values.toList()[index]),
                  onSelected: (_) => setState(() {
                    if (_weekDays.contains(days.values.toList()[index])) {
                      _weekDays.remove(days.values.toList()[index]);
                    } else {
                      _weekDays.add(days.values.toList()[index]);
                    }
                  }),
                  selectedColor: Theme.of(context).colorScheme.inversePrimary,
                  backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.scrim
                  ),
                );
              })
            ),
          ],
          if (_freq == "MONTHLY" || _freq == "YEARLY") ...[
            SizedBox(height: 8),
            RadioGroup<MonthDayType>(
              groupValue: _monthDay,
              onChanged: (value) => setState(() => _monthDay = value ?? _monthDay),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Radio<MonthDayType>(value: .fromBeggining),
                    title: TextFormField(
                      controller: _monthDayController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (_) {
                        if (_monthDayController.text.isEmpty) {
                          return widget.l10n.new_event_validator2;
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
                            DateUtils.getDaysInMonth(_start.year, _start.month)
                          ).toString();
                          return TextEditingValue(
                            text: text,
                            selection: TextSelection.collapsed(offset: text.length)
                          );
                        })
                      ],
                      selectAllOnFocus: false,
                      decoration: InputDecoration(label: Text(widget.l10n.new_event_month_day)),
                    ),
                  ),
                  ListTile(
                    leading: Radio<MonthDayType>(value: .lastDay),
                    title: Text(widget.l10n.new_event_last_day)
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
                              widget.l10n.monday: "MO",
                              widget.l10n.tuesday: "TU",
                              widget.l10n.wednesday: "WE",
                              widget.l10n.thursday: "TH",
                              widget.l10n.friday: "FR",
                              widget.l10n.saturday: "SA",
                              widget.l10n.sunday: "SU",
                            };
                            return ChoiceChip(
                              label: Text(days.keys.toList()[index]),
                              selected: _monthDayValue == days.values.toList()[index],
                              onSelected: (_) => setState(() {
                                _monthDayValue = days.values.toList()[index];
                                _monthDay = .days;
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
                              child: Text(_setpos < 5 ? widget.l10n.new_event_position(_setpos) : widget.l10n.new_event_last_of_the_month),
                            ),
                            Expanded(
                              child: Slider(
                                value: _setpos.toDouble(),
                                min: 1,
                                max: 5,
                                divisions: 4,
                                onChanged: (double value) => setState(() => _setpos = value.round()),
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
          if (_freq == "YEARLY") ...[
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: List.generate(12, (index) => ChoiceChip(
                label: Text([
                  widget.l10n.january,
                  widget.l10n.february,
                  widget.l10n.march,
                  widget.l10n.april,
                  widget.l10n.may,
                  widget.l10n.june,
                  widget.l10n.july,
                  widget.l10n.august,
                  widget.l10n.september,
                  widget.l10n.october,
                  widget.l10n.november,
                  widget.l10n.december,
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
                onPressed: () => setState(() => _interval = (_interval - 1).clamp(1, 365)),
                icon: const Icon(Icons.remove)
              ),
              Text(widget.l10n.new_event_interval(_interval.toString())),
              IconButton(
                onPressed: () => setState(() => _interval = (_interval + 1).clamp(1, 9999)),
                icon: const Icon(Icons.add)
              ),
            ],
          ),
          SizedBox(height: 8),
          RadioGroup<RepeatType>(
            groupValue: _repeatType,
            onChanged: (RepeatType? value) => setState(() => _repeatType = value ?? _repeatType),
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
                        onPressed: () => setState(() => _count = (_count - 1).clamp(2, 9999)),
                        icon: const Icon(Icons.remove)
                      ),
                      Text(widget.l10n.new_event_count(_count.toString())),
                      IconButton(
                        onPressed: () => setState(() => _count = (_count + 1).clamp(2, 9999)),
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
                          initialDate: _until,
                          title: Text(widget.l10n.new_event_until_title),
                          type: .date,
                        );
                        if (picked == null || picked.isBefore(DateTime.now())) return;
                        setState(() {
                          _until = picked;
                          _repeatType = .until;
                        });
                      },
                      child: Text(widget.l10n.new_event_until(toStringDate(_until, onlyDate: true)))
                    ),
                  )
                ),
                SizedBox(height: 8),
                ListTile(
                  leading: Radio<RepeatType>(value: .infinite),
                  title: Text(widget.l10n.new_event_never_end)
                )
              ],
            )
          )
        ],
      ),
    );
  }
}
