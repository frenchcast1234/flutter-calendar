import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:calendar/main.dart';
import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/model/events_manager.dart';
import 'package:calendar/util/storage.dart';

class ColorPickerDialog extends StatefulWidget {
  final AppLocalizations l10n;
  final EventsManager events;
  final FlutterLocalNotificationsPlugin plugin;
  const new({
    super.key,
    required this.l10n,
    required this.events,
    required this.plugin,
  });

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.l10n.settings_warning_title),
      content: Text(widget.l10n.settings_warning_content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), 
          child: Text(widget.l10n.navigation_cancel)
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
          child: Text(widget.l10n.navigation_ok),
        )
      ],
    );
  }
}