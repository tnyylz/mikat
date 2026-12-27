// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mîkat';

  @override
  String get navHome => 'Home';

  @override
  String get navQibla => 'Qibla';

  @override
  String get navQuran => 'Quran';

  @override
  String get navTools => 'Tools';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Device default';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get stateLoading => 'Loading...';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get stateRetry => 'Retry';

  @override
  String get stateEmptyTitle => 'Nothing to show yet';

  @override
  String get statePermissionRequiredTitle => 'Permission required';

  @override
  String get stateGrantPermission => 'Grant permission';

  @override
  String get homePlaceholderSubtitle =>
      'Prayer times and daily verse will appear here.';

  @override
  String get qiblaPlaceholderSubtitle =>
      'Qibla compass and bearing will appear here.';

  @override
  String get quranPlaceholderSubtitle =>
      'Surah list and reading view will appear here.';

  @override
  String get toolsPlaceholderSubtitle =>
      'Offline tools for daily worship and travel.';

  @override
  String get toolsDhikr => 'Dhikr Counter';

  @override
  String get toolsMonthlySchedule => 'Monthly Schedule';

  @override
  String get toolsHolyDays => 'Holy Days';

  @override
  String get toolsTravel => 'Travel';

  @override
  String get locationPickerTitle => 'Select Location';

  @override
  String get locationRationaleTitle => 'Approximate Location';

  @override
  String get locationRationaleBody =>
      'Your approximate location is used only on your device to find your nearest city and calculate prayer times and Qibla direction. It is never tracked in the background or sent to any server.';

  @override
  String get locationUseGpsButton => 'Use approximate location';

  @override
  String get locationPermissionDeniedNotice =>
      'Location access is unavailable. You can search and select your city manually below.';

  @override
  String get locationSearchHint => 'Search city or country...';

  @override
  String get locationNoResults => 'No matching cities found.';

  @override
  String get locationGeoNamesAttribution => 'City data: GeoNames (CC BY 4.0)';
}
