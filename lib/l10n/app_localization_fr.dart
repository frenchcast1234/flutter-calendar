// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localization.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get app_title => 'Calendrier';

  @override
  String get app_description =>
      'Un calendrier séparé de votre calendrier système.';

  @override
  String get new_event_title => 'Nouvel évémenement';

  @override
  String get new_event_name => 'Nom de l\'événement';

  @override
  String get new_event_description => 'Description';

  @override
  String get new_event_location => 'Lieu';

  @override
  String get new_event_is_all_day => 'Toute la journée ?';

  @override
  String new_event_start(Object start) {
    return 'Début : $start';
  }

  @override
  String get new_event_start_title =>
      'Choisissez une date et une heure de début';

  @override
  String new_event_end(Object end) {
    return 'Fin : $end';
  }

  @override
  String get new_event_end_title => 'Choisissez une date et une heure de fin';

  @override
  String get new_event_no_category => 'Aucune catégorie';

  @override
  String get new_event_repetition => 'Répétition';

  @override
  String get new_event_frequence => 'Fréquence';

  @override
  String get new_event_daily => 'Quotidienne';

  @override
  String get new_event_weekly => 'Hebdomadaire';

  @override
  String get new_event_monthly => 'Mensuelle';

  @override
  String get new_event_yearly => 'Annuelle';

  @override
  String new_event_interval(Object interval) {
    return 'Intervalle : $interval';
  }

  @override
  String new_event_count(Object count) {
    return 'Quantité : $count';
  }

  @override
  String new_event_until(Object until) {
    return 'Répéter jusqu\'à : $until';
  }

  @override
  String get new_event_until_title => 'Répéter jusqu\'à';

  @override
  String get new_event_never_end => 'Sans fin';

  @override
  String get new_event_month_day => 'Jour du mois';

  @override
  String get new_event_last_day => 'Dernier jour du mois';

  @override
  String new_event_position(Object pos) {
    return 'Position : $pos';
  }

  @override
  String get new_event_delete_tooltip => 'Supprimez cet événement';

  @override
  String get new_event_validator1 => 'Entrez un nom s\'il vous plaît';

  @override
  String get new_event_validator2 =>
      'Entrez le numéro du jour depuis le début du mois s\'il vous plaît';

  @override
  String get new_event_snackbar1 => 'La nouvelle fin est avant de début.';

  @override
  String get new_event_snackbar2 =>
      'Événement quotidiens mais aucun jour n\'est défini';

  @override
  String get new_event_snackbar3 => 'Jour de mois invalide';

  @override
  String get new_event_snackbar4 =>
      'Vous ne pouvez pas créer d\'événements avec un nom vide.';

  @override
  String get new_event_snackbar5 => 'Répétition invalide.';

  @override
  String get new_event_last_of_the_month => 'Dernier du mois';

  @override
  String new_event_remind(Object hours, Object minutes) {
    return 'Me rappeler ${hours}h$minutes avant.';
  }

  @override
  String get new_event_remind_title => 'Me rappeler';

  @override
  String new_event_remind_minutes(Object minutes) {
    return '$minutes minutes avant le début';
  }

  @override
  String new_event_remind_hours(Object hours) {
    return '$hours heures avant le début';
  }

  @override
  String get new_event_remind0 => 'Au moment de l\'événement';

  @override
  String get monday => 'Lundi';

  @override
  String get tuesday => 'Mardi';

  @override
  String get wednesday => 'Mercredi';

  @override
  String get thursday => 'Jeudi';

  @override
  String get friday => 'Vendredi';

  @override
  String get saturday => 'Samedi';

  @override
  String get sunday => 'Dimanche';

  @override
  String get january => 'Janvier';

  @override
  String get february => 'Février';

  @override
  String get march => 'Mars';

  @override
  String get april => 'Avril';

  @override
  String get may => 'Mai';

  @override
  String get june => 'Juin';

  @override
  String get july => 'Juillet';

  @override
  String get august => 'Août';

  @override
  String get september => 'Septembre';

  @override
  String get october => 'Octobre';

  @override
  String get november => 'Novembre';

  @override
  String get december => 'Decembre';

  @override
  String get navigation_ok => 'OK';

  @override
  String get navigation_cancel => 'Annuler';

  @override
  String get navigation_submit => 'Soumettre';

  @override
  String get drawer_change_calendar_view => 'Changer la vue du calendrier';

  @override
  String get drawer_day => 'Par jour';

  @override
  String get drawer_week => 'Par semaine';

  @override
  String get drawer_month => 'Par mois';

  @override
  String get categories_title => 'Catégories';

  @override
  String get categories_new => 'Nouvelle catégorie';

  @override
  String get categories_name => 'Nom de la catégorie';

  @override
  String get category_pick => 'Choisissez une catégorie';

  @override
  String get category_snackbar1 => 'Les catégories doivent avoir un nom.';

  @override
  String get category_edit => 'Modifier';

  @override
  String get red => 'Rouge';

  @override
  String get green => 'Vert';

  @override
  String get blue => 'Bleu';

  @override
  String get orange => 'Orange';

  @override
  String get yellow => 'Jaune';

  @override
  String get purple => 'Violet';

  @override
  String get pink => 'Rose';

  @override
  String get pick_a_color => 'Choisissez une couleur pour l\'application';

  @override
  String get settings_title => 'Paramètres';

  @override
  String get settings_precision =>
      'Ouvre une vue du jour pour plus de précision dans les vues par mois et par semaine';

  @override
  String get settings_24_hours_mode => 'Mode 24 heures';

  @override
  String get settings_reset => 'Réinitialiser';

  @override
  String get settings_choose_app_color =>
      'Choisissez une couleur pour l\'application';

  @override
  String get settings_test => 'Test de notifications';

  @override
  String get settings_warning_title => 'Attention';

  @override
  String get settings_warning_content =>
      'Vous êtes sur le point de tout réinitialiser.';

  @override
  String get settings_notification_test => 'Tester les notifications';

  @override
  String get settings_import => 'Importer des événements';

  @override
  String get settings_export => 'Exporter des événements';

  @override
  String get settings_change_language => 'Changer la langue de l\'application';

  @override
  String get settings_system => 'Utiliser le langage du système';

  @override
  String get main_tooltip1 => 'Aujourd\'hui';

  @override
  String get main_tooltip2 => 'Nouvel événement';
}
