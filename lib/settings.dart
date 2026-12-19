import 'package:calendar/storage.dart';
import 'package:material_ui/material_ui.dart';
import 'main.dart';
import 'package:provider/provider.dart';
import 'event.dart';

class SettingsPage extends StatefulWidget {
  final Event events;
  const new({super.key, required this.events});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        actions: [
          Switch(
            value: context.read<ThemeNotifier>().mode == .dark,
            onChanged: (value) => context.read<ThemeNotifier>().toggle(value),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 16),
          SizedBox(
            height: 40,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: () async {
                  await showDialog(
                    context: context, 
                    builder: (context) => AlertDialog(
                      title: const Text("Be careful"),
                      content: const Text("This will reset everything."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context), 
                          child: const Text("Cancel")
                        ),
                        TextButton(
                          onPressed: () {
                            resetData();
                            widget.events.deleteAllElements();
                            Navigator.pop(context);
                          },
                          child: const Text("OK"),
                        )
                      ],
                    )
                  );
                },
                child: const Text("Reset")
              ),
            ),
          )
        ],
      ),
    );
  }
}