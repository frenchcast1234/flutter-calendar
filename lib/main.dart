import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart';

import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/pages/main_page.dart';
import 'package:calendar/util/android.dart';
import 'package:calendar/util/location.dart';
import 'package:calendar/util/storage.dart';

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = !getValue("settings.theme") ? .light : .dark;
  ThemeMode get mode => _mode;
  void setMode(bool dark) {
    _mode = dark ? .dark : .light;
    notifyListeners();
    setValue("settings.theme", _mode == .dark);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterLocalNotificationsPlugin plugin = await initAndroid();
  Location location = await initLocation();
  await start();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: MyApp(plugin: plugin, location: location),
    ),
  );
}

class MyApp extends StatefulWidget {
  final FlutterLocalNotificationsPlugin plugin;
  final Location location;
  static final ValueNotifier<Color> seedColor = ValueNotifier(Color(getValue("settings.seedColor")));
  static final ValueNotifier<String?> localeCode = ValueNotifier(getValue("settings.localeCode"));
  const MyApp({super.key, required this.plugin, required this.location});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([MyApp.seedColor, MyApp.localeCode]), 
      builder: (context, _) {
        ColorScheme lightColorScheme = .fromSeed(seedColor: MyApp.seedColor.value);
        ColorScheme darkColorScheme = .fromSeed(seedColor: MyApp.seedColor.value, brightness: Brightness.dark);
        
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.app_title,
          locale: MyApp.localeCode.value == null 
              ? null
              : Locale(MyApp.localeCode.value!),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            DefaultMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          themeMode: context.watch<ThemeNotifier>().mode,
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: lightColorScheme,
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                foregroundColor: lightColorScheme.onPrimary,
              )
            ),
            switchTheme: SwitchThemeData(
              trackColor: WidgetStatePropertyAll<Color>(lightColorScheme.primary),
              thumbColor: WidgetStatePropertyAll<Color>(lightColorScheme.onPrimary),
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: darkColorScheme,
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkColorScheme.primary,
                foregroundColor: darkColorScheme.onPrimary,
              )
            ),
            switchTheme: SwitchThemeData(
              trackColor: WidgetStatePropertyAll<Color>(darkColorScheme.primary),
              thumbColor: WidgetStatePropertyAll<Color>(darkColorScheme.onPrimary),
            ),
          ),
          builder: (context, child) => MaterialUiCompatibilityBridge(
            child: SafeArea(
              top: false,
              bottom: true,
              child: child!,
            )
          ),
          home: MainPage(plugin: widget.plugin, location: widget.location),
        );
      }
    );
  }
}
