import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localization_en.dart';
import 'app_localization_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localization.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @app_title.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get app_title;

  /// No description provided for @app_description.
  ///
  /// In en, this message translates to:
  /// **'A separated calendar from your system calendar.'**
  String get app_description;

  /// No description provided for @new_event_title.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get new_event_title;

  /// No description provided for @new_event_name.
  ///
  /// In en, this message translates to:
  /// **'Event name'**
  String get new_event_name;

  /// No description provided for @new_event_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get new_event_description;

  /// No description provided for @new_event_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get new_event_location;

  /// No description provided for @new_event_is_all_day.
  ///
  /// In en, this message translates to:
  /// **'Is all day ?'**
  String get new_event_is_all_day;

  /// No description provided for @new_event_start.
  ///
  /// In en, this message translates to:
  /// **'Start: {start}'**
  String new_event_start(Object start);

  /// No description provided for @new_event_start_title.
  ///
  /// In en, this message translates to:
  /// **'Select a start date and time'**
  String get new_event_start_title;

  /// No description provided for @new_event_end.
  ///
  /// In en, this message translates to:
  /// **'End: {end}'**
  String new_event_end(Object end);

  /// No description provided for @new_event_end_title.
  ///
  /// In en, this message translates to:
  /// **'Select a end date and time'**
  String get new_event_end_title;

  /// No description provided for @new_event_no_category.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get new_event_no_category;

  /// No description provided for @new_event_repetition.
  ///
  /// In en, this message translates to:
  /// **'Repetition'**
  String get new_event_repetition;

  /// No description provided for @new_event_frequence.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get new_event_frequence;

  /// No description provided for @new_event_daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get new_event_daily;

  /// No description provided for @new_event_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get new_event_weekly;

  /// No description provided for @new_event_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get new_event_monthly;

  /// No description provided for @new_event_yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get new_event_yearly;

  /// No description provided for @new_event_interval.
  ///
  /// In en, this message translates to:
  /// **'Interval: {interval}'**
  String new_event_interval(Object interval);

  /// No description provided for @new_event_count.
  ///
  /// In en, this message translates to:
  /// **'Count: {count}'**
  String new_event_count(Object count);

  /// No description provided for @new_event_until.
  ///
  /// In en, this message translates to:
  /// **'Repeat until: {until}'**
  String new_event_until(Object until);

  /// No description provided for @new_event_until_title.
  ///
  /// In en, this message translates to:
  /// **'Repeat until'**
  String get new_event_until_title;

  /// No description provided for @new_event_never_end.
  ///
  /// In en, this message translates to:
  /// **'Never end'**
  String get new_event_never_end;

  /// No description provided for @new_event_month_day.
  ///
  /// In en, this message translates to:
  /// **'Month day'**
  String get new_event_month_day;

  /// No description provided for @new_event_last_day.
  ///
  /// In en, this message translates to:
  /// **'Last day of the month'**
  String get new_event_last_day;

  /// No description provided for @new_event_position.
  ///
  /// In en, this message translates to:
  /// **'Position: {pos}'**
  String new_event_position(Object pos);

  /// No description provided for @new_event_delete_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete this event'**
  String get new_event_delete_tooltip;

  /// No description provided for @new_event_validator1.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get new_event_validator1;

  /// No description provided for @new_event_validator2.
  ///
  /// In en, this message translates to:
  /// **'Please enter the day\'s number from the beggining of the month'**
  String get new_event_validator2;

  /// No description provided for @new_event_snackbar1.
  ///
  /// In en, this message translates to:
  /// **'New end if before start.'**
  String get new_event_snackbar1;

  /// No description provided for @new_event_snackbar2.
  ///
  /// In en, this message translates to:
  /// **'Weekly event but 0 days are defined.'**
  String get new_event_snackbar2;

  /// No description provided for @new_event_snackbar3.
  ///
  /// In en, this message translates to:
  /// **'Invalid month day'**
  String get new_event_snackbar3;

  /// No description provided for @new_event_snackbar4.
  ///
  /// In en, this message translates to:
  /// **'Can\'t create an event with an empty name.'**
  String get new_event_snackbar4;

  /// No description provided for @new_event_snackbar5.
  ///
  /// In en, this message translates to:
  /// **'Invalid repetition.'**
  String get new_event_snackbar5;

  /// No description provided for @new_event_last_of_the_month.
  ///
  /// In en, this message translates to:
  /// **'Last of the month'**
  String get new_event_last_of_the_month;

  /// No description provided for @new_event_remind.
  ///
  /// In en, this message translates to:
  /// **'Remind me {hours}:{minutes} before'**
  String new_event_remind(Object hours, Object minutes);

  /// No description provided for @new_event_remind_title.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get new_event_remind_title;

  /// No description provided for @new_event_remind_minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before start'**
  String new_event_remind_minutes(Object minutes);

  /// No description provided for @new_event_remind_hours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours before start'**
  String new_event_remind_hours(Object hours);

  /// No description provided for @new_event_remind0.
  ///
  /// In en, this message translates to:
  /// **'At the time of the event'**
  String get new_event_remind0;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @navigation_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get navigation_ok;

  /// No description provided for @navigation_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get navigation_cancel;

  /// No description provided for @navigation_submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get navigation_submit;

  /// No description provided for @drawer_change_calendar_view.
  ///
  /// In en, this message translates to:
  /// **'Change calendar view'**
  String get drawer_change_calendar_view;

  /// No description provided for @drawer_day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get drawer_day;

  /// No description provided for @drawer_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get drawer_week;

  /// No description provided for @drawer_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get drawer_month;

  /// No description provided for @categories_title.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories_title;

  /// No description provided for @categories_new.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categories_new;

  /// No description provided for @categories_name.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categories_name;

  /// No description provided for @category_pick.
  ///
  /// In en, this message translates to:
  /// **'Pick a category'**
  String get category_pick;

  /// No description provided for @category_snackbar1.
  ///
  /// In en, this message translates to:
  /// **'Categories must have a name'**
  String get category_snackbar1;

  /// No description provided for @category_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get category_edit;

  /// No description provided for @red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get red;

  /// No description provided for @green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get green;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get orange;

  /// No description provided for @yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get yellow;

  /// No description provided for @purple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get purple;

  /// No description provided for @pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get pink;

  /// No description provided for @pick_a_color.
  ///
  /// In en, this message translates to:
  /// **'Pick a color'**
  String get pick_a_color;

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_precision.
  ///
  /// In en, this message translates to:
  /// **'Open a day view for more precision in month and week view'**
  String get settings_precision;

  /// No description provided for @settings_24_hours_mode.
  ///
  /// In en, this message translates to:
  /// **'24 hours mode'**
  String get settings_24_hours_mode;

  /// No description provided for @settings_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settings_reset;

  /// No description provided for @settings_choose_app_color.
  ///
  /// In en, this message translates to:
  /// **'Choose app color'**
  String get settings_choose_app_color;

  /// No description provided for @settings_test.
  ///
  /// In en, this message translates to:
  /// **'Test notifications'**
  String get settings_test;

  /// No description provided for @settings_warning_title.
  ///
  /// In en, this message translates to:
  /// **'Be careful'**
  String get settings_warning_title;

  /// No description provided for @settings_warning_content.
  ///
  /// In en, this message translates to:
  /// **'You\'re going to reset everything.'**
  String get settings_warning_content;

  /// No description provided for @settings_notification_test.
  ///
  /// In en, this message translates to:
  /// **'Notifications test'**
  String get settings_notification_test;

  /// No description provided for @settings_import.
  ///
  /// In en, this message translates to:
  /// **'Import events'**
  String get settings_import;

  /// No description provided for @settings_export.
  ///
  /// In en, this message translates to:
  /// **'Export events'**
  String get settings_export;

  /// No description provided for @settings_change_language.
  ///
  /// In en, this message translates to:
  /// **'Change current app language'**
  String get settings_change_language;

  /// No description provided for @settings_system.
  ///
  /// In en, this message translates to:
  /// **'Use system language'**
  String get settings_system;

  /// No description provided for @main_tooltip1.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get main_tooltip1;

  /// No description provided for @main_tooltip2.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get main_tooltip2;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
