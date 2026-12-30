// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localization.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'Calendar';

  @override
  String get app_description =>
      'A separated calendar from your system calendar.';

  @override
  String get new_event_title => 'New event';

  @override
  String get new_event_name => 'Event name';

  @override
  String get new_event_description => 'Description';

  @override
  String get new_event_location => 'Location';

  @override
  String get new_event_is_all_day => 'Is all day ?';

  @override
  String new_event_start(Object start) {
    return 'Start: $start';
  }

  @override
  String get new_event_start_title => 'Select a start date and time';

  @override
  String new_event_end(Object end) {
    return 'End: $end';
  }

  @override
  String get new_event_end_title => 'Select a end date and time';

  @override
  String get new_event_no_category => 'No category';

  @override
  String get new_event_repetition => 'Repetition';

  @override
  String get new_event_frequence => 'Frequency';

  @override
  String get new_event_daily => 'Daily';

  @override
  String get new_event_weekly => 'Weekly';

  @override
  String get new_event_monthly => 'Monthly';

  @override
  String get new_event_yearly => 'Yearly';

  @override
  String new_event_interval(Object interval) {
    return 'Interval: $interval';
  }

  @override
  String new_event_count(Object count) {
    return 'Count: $count';
  }

  @override
  String new_event_until(Object until) {
    return 'Repeat until: $until';
  }

  @override
  String get new_event_until_title => 'Repeat until';

  @override
  String get new_event_never_end => 'Never end';

  @override
  String get new_event_month_day => 'Month day';

  @override
  String get new_event_last_day => 'Last day of the month';

  @override
  String new_event_position(Object pos) {
    return 'Position: $pos';
  }

  @override
  String get new_event_delete_tooltip => 'Delete this event';

  @override
  String get new_event_validator1 => 'Please enter a name';

  @override
  String get new_event_validator2 =>
      'Please enter the day\'s number from the beggining of the month';

  @override
  String get new_event_snackbar1 => 'New end if before start.';

  @override
  String get new_event_snackbar2 => 'Weekly event but 0 days are defined.';

  @override
  String get new_event_snackbar3 => 'Invalid month day';

  @override
  String get new_event_snackbar4 =>
      'Can\'t create an event with an empty name.';

  @override
  String get new_event_snackbar5 => 'Invalid repetition.';

  @override
  String get new_event_last_of_the_month => 'Last of the month';

  @override
  String new_event_remind(Object hours, Object minutes) {
    return 'Remind me $hours:$minutes before';
  }

  @override
  String get new_event_remind_title => 'Remind me';

  @override
  String new_event_remind_minutes(Object minutes) {
    return '$minutes minutes before start';
  }

  @override
  String new_event_remind_hours(Object hours) {
    return '$hours hours before start';
  }

  @override
  String get new_event_remind0 => 'At the time of the event';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'March';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get july => 'July';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'October';

  @override
  String get november => 'November';

  @override
  String get december => 'December';

  @override
  String get navigation_ok => 'OK';

  @override
  String get navigation_cancel => 'Cancel';

  @override
  String get navigation_submit => 'Submit';

  @override
  String get drawer_change_calendar_view => 'Change calendar view';

  @override
  String get drawer_day => 'Day';

  @override
  String get drawer_week => 'Week';

  @override
  String get drawer_month => 'Month';

  @override
  String get categories_title => 'Categories';

  @override
  String get categories_new => 'New category';

  @override
  String get categories_name => 'Category name';

  @override
  String get category_pick => 'Pick a category';

  @override
  String get category_snackbar1 => 'Categories must have a name';

  @override
  String get category_edit => 'Edit';

  @override
  String get red => 'Red';

  @override
  String get green => 'Green';

  @override
  String get blue => 'Blue';

  @override
  String get orange => 'Orange';

  @override
  String get yellow => 'Yellow';

  @override
  String get purple => 'Purple';

  @override
  String get pink => 'Pink';

  @override
  String get pick_a_color => 'Pick a color';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_precision =>
      'Open a day view for more precision in month and week view';

  @override
  String get settings_24_hours_mode => '24 hours mode';

  @override
  String get settings_reset => 'Reset';

  @override
  String get settings_choose_app_color => 'Choose app color';

  @override
  String get settings_test => 'Test notifications';

  @override
  String get settings_warning_title => 'Be careful';

  @override
  String get settings_warning_content => 'You\'re going to reset everything.';

  @override
  String get settings_notification_test => 'Notifications test';

  @override
  String get settings_import => 'Import events';

  @override
  String get settings_export => 'Export events';

  @override
  String get settings_change_language => 'Change current app language';

  @override
  String get settings_system => 'Use system language';

  @override
  String get main_tooltip1 => 'Today';

  @override
  String get main_tooltip2 => 'New event';
}
