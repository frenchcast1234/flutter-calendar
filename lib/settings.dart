import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/storage.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:calendar/main.dart';
import 'package:provider/provider.dart';
import 'package:calendar/event.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:calendar/new_event.dart';

class SettingsPage extends StatefulWidget {
  final Event events;
  final FlutterLocalNotificationsPlugin plugin;
  final Location location;
  const new({super.key, required this.events, required this.plugin, required this.location});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          l10n.settings_title,
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        actions: [
          Switch(
            value: context.read<ThemeNotifier>().mode == .dark,
            onChanged: (value) => context.read<ThemeNotifier>().setMode(value),
            trackColor: WidgetStatePropertyAll<Color>(Theme.of(context).colorScheme.onPrimary),
            thumbColor: WidgetStatePropertyAll<Color>(Theme.of(context).colorScheme.primary),
            trackOutlineColor: WidgetStatePropertyAll<Color>(Colors.transparent),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: Text(
                    l10n.settings_precision, 
                    softWrap: true, 
                    maxLines: 3, 
                    overflow: TextOverflow.ellipsis
                  ),
                ),
                Switch(
                  value: getValue("settings.showDayViewForMorePrecision"),
                  onChanged: (value) => setState(() => setValue("settings.showDayViewForMorePrecision", value)),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: Text(
                    l10n.settings_24_hours_mode, 
                    softWrap: true, 
                    maxLines: 3, 
                    overflow: TextOverflow.ellipsis
                  ),
                ),
                Switch(
                  value: getValue("settings.24HoursMode"),
                  onChanged: (value) => setState(() => setValue("settings.24HoursMode", value)),
                ),
              ],
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 40,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await showDialog(
                    context: context, 
                    builder: (context) => AlertDialog(
                      title: Text(l10n.settings_warning_title),
                      content: Text(l10n.settings_warning_content),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context), 
                          child: Text(l10n.navigation_cancel)
                        ),
                        TextButton(
                          onPressed: () async {
                            resetData();
                            widget.events.deleteAllElements();
                            await widget.plugin.cancelAll();
                            if (!context.mounted) return;
                            context.read<ThemeNotifier>().setMode(getValue("settings.theme") == "dark");
                            MyApp.seedColor.value = Color(getValue("settings.seedColor"));
                            Navigator.pop(context);
                          },
                          child: Text(l10n.navigation_ok),
                        )
                      ],
                    )
                  );
                },
                child: Text(l10n.settings_reset)
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 40,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  bool initialTheme = context.read<ThemeNotifier>().mode == .dark;
                  Color initialColor = Color(getValue("settings.seedColor"));
                  await showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (builder) {
                      return AlertDialog(
                        title: Text(l10n.pick_a_color),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ColorPicker(
                              color: MyApp.seedColor.value,
                              onColorChanged: (color) => setState(() {
                                MyApp.seedColor.value = color;
                              }),
                              pickersEnabled: const {
                                ColorPickerType.primary: false,
                                ColorPickerType.accent: false,
                                ColorPickerType.wheel: true,
                              },
                              showColorCode: true,
                              colorCodeHasColor: true,
                              enableShadesSelection: false,
                              copyPasteBehavior: const ColorPickerCopyPasteBehavior(
                                copyFormat: ColorPickerCopyFormat.hexRRGGBB,
                                parseShortHexCode: true,
                              ),
                            ),
                            Switch(
                              value: context.read<ThemeNotifier>().mode == .dark,
                              onChanged: (value) => context.read<ThemeNotifier>().setMode(value),
                            ),
                          ]
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              MyApp.seedColor.value = initialColor;
                              context.read<ThemeNotifier>().setMode(initialTheme);
                              Navigator.pop(context);
                            },
                            child: Text(l10n.navigation_cancel),
                          ),
                          TextButton(
                            onPressed: () {
                              setValue("settings.seedColor", MyApp.seedColor.value.toARGB32());
                              Navigator.pop(context);
                            }, 
                            child: Text(l10n.navigation_ok)
                          ),
                        ],
                      );
                    },
                  );
                },
                child: FittedBox(
                  fit: .scaleDown,
                  child: Text(l10n.settings_choose_app_color),
                )
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 40,
              width: double.infinity,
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
                  await widget.plugin.show(
                    id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                    title: "Title",
                    body: "Body",
                    notificationDetails: details,
                  );

                  if (defaultTargetPlatform == TargetPlatform.android) {
                    await widget.plugin.zonedSchedule(
                      id: DateTime.now().millisecondsSinceEpoch ~/ 1000 + 1,
                      title: "Title 5s",
                      body: "Body 5s",
                      scheduledDate: TZDateTime.now(getLocation(widget.location.name)).add(const Duration(seconds: 5)), 
                      notificationDetails: details, 
                      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle
                    );
                  }
                }, 
                child: Text(l10n.settings_notification_test)
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () => exportEvents(), 
                child: Text(l10n.settings_export)
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () async {
                  final Map? imported = await importEvents();
                  if (imported == null) return;
                  final Map categories = getCategories();
                  NotificationDetails details = const NotificationDetails(
                    android: AndroidNotificationDetails(
                      "0e9f2cdc", 
                      "Event notification channel",
                      channelDescription: "Event description",
                      importance: Importance.high,
                    ),
                    linux: LinuxNotificationDetails()
                  );
                  for (MapEntry entry in imported["events"].entries) {
                    Map value = entry.value;
                    String? category = categories.containsKey(value["category"]) ? value["category"] : null;
                    DateTime start = DateTime.parse(value["start"]);
                    widget.events.addEvent(
                      Appointment(
                        startTime: start,
                        endTime: DateTime.parse(value["end"]),
                        subject: value["title"],
                        notes: value["description"],
                        color: Color(value["color"] ?? categories[category]?["color"] ?? Colors.blue.toARGB32()),
                        id: int.parse(entry.key),
                        resourceIds: [
                          category ?? "null",
                          value["rrule"] ?? "null",
                          value["before"] ?? "null"
                        ],
                        isAllDay: value["allDay"],
                        location: value["location"],
                        recurrenceRule: value["rrule"] == null ? null : parseRRULE(value["rrule"]),
                      ),
                    );
                    List parts = (value["before"] ?? Duration.zero.toString()).split(":");
                    if (
                      value["before"] ?? "null" != "null"
                      && (
                        value["allDay"] 
                            ? DateTime(start.year, start.month, start.day, 0, 0) 
                            : start
                      ).subtract(
                        Duration(
                          hours: int.parse(parts[parts.length - 3]), 
                          minutes: int.parse(parts[parts.length - 2])
                        )
                      ).isAfter(DateTime.now()) 
                      && defaultTargetPlatform == TargetPlatform.android
                    ) {
                      await widget.plugin.zonedSchedule(
                        id: int.parse(entry.key),
                        title: value["title"],
                        body: value["description"],
                        scheduledDate: TZDateTime.from((value["allDay"] ? DateTime(start.year, start.month, start.day, 0, 0) : start).subtract(Duration(
                          hours: int.parse(parts[parts.length - 3]), 
                          minutes: int.parse(parts[parts.length - 2])
                        )), widget.location), 
                        notificationDetails: details, 
                        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle
                      );
                    }
                  }
                },
                child: Text(l10n.settings_import)
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () async {
                  Map<String, String?> languages = {
                    l10n.settings_system: null,
                    "English": "en",
                    "Français": "fr",
                  };
                  await showModalBottomSheet(
                    context: context,
                    sheetAnimationStyle: AnimationStyle(
                      duration: Duration(milliseconds: 300),
                      reverseDuration: Duration(milliseconds: 400),
                    ),
                    builder: (builder) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: List.generate(3, (index) => ListTile(
                          title: Text(languages.keys.toList()[index]),
                          onTap: () {
                            Navigator.pop(builder);
                            MyApp.localeCode.value = languages.values.toList()[index];
                          },
                        )),
                      ),
                    )
                  );
                }, 
                child: Text(l10n.settings_change_language)
              ),
            )
          ],
        ),
      )
    );
  }
}