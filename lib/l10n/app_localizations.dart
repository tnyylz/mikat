import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Mîkat'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get navQibla;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get navTools;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get settingsLanguageTurkish;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get stateLoading;

  /// No description provided for @stateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get stateErrorTitle;

  /// No description provided for @stateRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get stateRetry;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get stateEmptyTitle;

  /// No description provided for @statePermissionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get statePermissionRequiredTitle;

  /// No description provided for @stateGrantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant permission'**
  String get stateGrantPermission;

  /// No description provided for @homePlaceholderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times and daily verse will appear here.'**
  String get homePlaceholderSubtitle;

  /// No description provided for @qiblaPlaceholderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla compass and bearing will appear here.'**
  String get qiblaPlaceholderSubtitle;

  /// No description provided for @quranPlaceholderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Surah list and reading view will appear here.'**
  String get quranPlaceholderSubtitle;

  /// No description provided for @toolsPlaceholderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline tools for daily worship and travel.'**
  String get toolsPlaceholderSubtitle;

  /// No description provided for @toolsDhikr.
  ///
  /// In en, this message translates to:
  /// **'Dhikr Counter'**
  String get toolsDhikr;

  /// No description provided for @toolsMonthlySchedule.
  ///
  /// In en, this message translates to:
  /// **'Monthly Schedule'**
  String get toolsMonthlySchedule;

  /// No description provided for @toolsHolyDays.
  ///
  /// In en, this message translates to:
  /// **'Holy Days'**
  String get toolsHolyDays;

  /// No description provided for @toolsTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get toolsTravel;

  /// No description provided for @locationPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get locationPickerTitle;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Approximate Location'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Your approximate location is used only on your device to find your nearest city and calculate prayer times and Qibla direction. It is never tracked in the background or sent to any server.'**
  String get locationRationaleBody;

  /// No description provided for @locationUseGpsButton.
  ///
  /// In en, this message translates to:
  /// **'Use approximate location'**
  String get locationUseGpsButton;

  /// No description provided for @locationPermissionDeniedNotice.
  ///
  /// In en, this message translates to:
  /// **'Location access is unavailable. You can search and select your city manually below.'**
  String get locationPermissionDeniedNotice;

  /// No description provided for @locationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search city or country...'**
  String get locationSearchHint;

  /// No description provided for @locationNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching cities found.'**
  String get locationNoResults;

  /// No description provided for @locationGeoNamesAttribution.
  ///
  /// In en, this message translates to:
  /// **'City data: GeoNames (CC BY 4.0)'**
  String get locationGeoNamesAttribution;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @hijriMonth1.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Awwal'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Thani'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Ula'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Akhirah'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In en, this message translates to:
  /// **'Sha\'ban'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth9.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriMonth9;

  /// No description provided for @hijriMonth10.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qi\'dah'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriMonth12;

  /// No description provided for @homeNoLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your Location'**
  String get homeNoLocationTitle;

  /// No description provided for @homeNoLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city or use approximate location to calculate prayer times offline.'**
  String get homeNoLocationSubtitle;

  /// No description provided for @homeSelectLocationAction.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get homeSelectLocationAction;

  /// No description provided for @homeNextPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {prayer}'**
  String homeNextPrayerLabel(String prayer);

  /// No description provided for @homeTomorrowTag.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get homeTomorrowTag;

  /// No description provided for @homeKerahatSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Kerahat Windows'**
  String get homeKerahatSectionTitle;

  /// No description provided for @settingsPrayerSection.
  ///
  /// In en, this message translates to:
  /// **'Location & Prayer Times'**
  String get settingsPrayerSection;

  /// No description provided for @settingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// No description provided for @settingsLocationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get settingsLocationNotSet;

  /// No description provided for @settingsLocationSourceGps.
  ///
  /// In en, this message translates to:
  /// **'Approximate GPS'**
  String get settingsLocationSourceGps;

  /// No description provided for @settingsLocationSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual selection'**
  String get settingsLocationSourceManual;

  /// No description provided for @settingsCalculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation Settings'**
  String get settingsCalculation;

  /// No description provided for @calcMethodSection.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get calcMethodSection;

  /// No description provided for @calcMethodAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (by country)'**
  String get calcMethodAuto;

  /// No description provided for @calcMethodTurkiye.
  ///
  /// In en, this message translates to:
  /// **'Türkiye (Diyanet approx.)'**
  String get calcMethodTurkiye;

  /// No description provided for @calcMethodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get calcMethodMwl;

  /// No description provided for @calcMethodNorthAmerica.
  ///
  /// In en, this message translates to:
  /// **'North America (ISNA)'**
  String get calcMethodNorthAmerica;

  /// No description provided for @calcMethodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura (Makkah)'**
  String get calcMethodUmmAlQura;

  /// No description provided for @calcMethodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority'**
  String get calcMethodEgyptian;

  /// No description provided for @calcMethodKarachi.
  ///
  /// In en, this message translates to:
  /// **'University of Islamic Sciences, Karachi'**
  String get calcMethodKarachi;

  /// No description provided for @calcMethodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get calcMethodDubai;

  /// No description provided for @calcMethodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get calcMethodKuwait;

  /// No description provided for @calcMethodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get calcMethodQatar;

  /// No description provided for @calcMethodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get calcMethodSingapore;

  /// No description provided for @calcTurkiyeApproximateNote.
  ///
  /// In en, this message translates to:
  /// **'The Türkiye method approximates official Diyanet times; use minute offsets below if needed.'**
  String get calcTurkiyeApproximateNote;

  /// No description provided for @calcAsrSection.
  ///
  /// In en, this message translates to:
  /// **'Asr Calculation'**
  String get calcAsrSection;

  /// No description provided for @calcAsrStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi\'i, Maliki, Hanbali)'**
  String get calcAsrStandard;

  /// No description provided for @calcAsrHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get calcAsrHanafi;

  /// No description provided for @calcAdjustmentsSection.
  ///
  /// In en, this message translates to:
  /// **'Manual Adjustments (±30 min)'**
  String get calcAdjustmentsSection;

  /// No description provided for @calcResetAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Reset adjustments'**
  String get calcResetAdjustments;

  /// No description provided for @calcMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String calcMinutesShort(String minutes);

  /// No description provided for @qiblaNoLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city or approximate location to calculate the Qibla bearing.'**
  String get qiblaNoLocationSubtitle;

  /// No description provided for @qiblaBearingLabel.
  ///
  /// In en, this message translates to:
  /// **'Qibla angle (True North)'**
  String get qiblaBearingLabel;

  /// No description provided for @qiblaDeclinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Magnetic declination'**
  String get qiblaDeclinationLabel;

  /// No description provided for @qiblaAlignedLabel.
  ///
  /// In en, this message translates to:
  /// **'Facing Qibla'**
  String get qiblaAlignedLabel;

  /// No description provided for @qiblaCalibrationWarning.
  ///
  /// In en, this message translates to:
  /// **'Low compass accuracy. Calibrate by moving your phone in a figure-8.'**
  String get qiblaCalibrationWarning;

  /// No description provided for @qiblaNoSensorTitle.
  ///
  /// In en, this message translates to:
  /// **'Compass sensor unavailable'**
  String get qiblaNoSensorTitle;

  /// No description provided for @qiblaNoSensorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Showing Qibla angle from True North only.'**
  String get qiblaNoSensorSubtitle;

  /// No description provided for @qiblaNorthShort.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get qiblaNorthShort;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'7-day schedule & Friday reminder'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @notifPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Permissions'**
  String get notifPermissionsTitle;

  /// No description provided for @notifPermissionNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is off. Prayer alerts will not appear until you grant permission.'**
  String get notifPermissionNotificationsDenied;

  /// No description provided for @notifPermissionExactDenied.
  ///
  /// In en, this message translates to:
  /// **'Exact alarm permission is off. Notifications may arrive a few minutes late under battery optimization.'**
  String get notifPermissionExactDenied;

  /// No description provided for @notifPermissionAllGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications and exact alarms are enabled for 7-day scheduling.'**
  String get notifPermissionAllGranted;

  /// No description provided for @notifRequestPermissionsButton.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications & exact alarms'**
  String get notifRequestPermissionsButton;

  /// No description provided for @notifPrayersSection.
  ///
  /// In en, this message translates to:
  /// **'Prayer Notifications'**
  String get notifPrayersSection;

  /// No description provided for @notifOffsetOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get notifOffsetOnTime;

  /// No description provided for @notifOffset15Min.
  ///
  /// In en, this message translates to:
  /// **'15 min before'**
  String get notifOffset15Min;

  /// No description provided for @notifOffset30Min.
  ///
  /// In en, this message translates to:
  /// **'30 min before'**
  String get notifOffset30Min;

  /// No description provided for @notifFridaySection.
  ///
  /// In en, this message translates to:
  /// **'Friday Reminder'**
  String get notifFridaySection;

  /// No description provided for @notifFridayToggle.
  ///
  /// In en, this message translates to:
  /// **'Friday reminder (Surah Al-Kahf)'**
  String get notifFridayToggle;

  /// No description provided for @notifFridayMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before Dhuhr'**
  String notifFridayMinutesBefore(String minutes);

  /// No description provided for @notifPrayerOnTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} time'**
  String notifPrayerOnTimeTitle(String prayer);

  /// No description provided for @notifPrayerOnTimeBody.
  ///
  /// In en, this message translates to:
  /// **'It is time for prayer in {city}.'**
  String notifPrayerOnTimeBody(String city);

  /// No description provided for @notifPrayerBeforeTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in {minutes} min'**
  String notifPrayerBeforeTitle(String prayer, String minutes);

  /// No description provided for @notifPrayerBeforeBody.
  ///
  /// In en, this message translates to:
  /// **'Upcoming prayer time in {city}.'**
  String notifPrayerBeforeBody(String city);

  /// No description provided for @notifFridayTitle.
  ///
  /// In en, this message translates to:
  /// **'Friday Reminder'**
  String get notifFridayTitle;

  /// No description provided for @notifFridayBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the Quran (Surah Al-Kahf).'**
  String get notifFridayBody;

  /// No description provided for @quranEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran data not added yet'**
  String get quranEmptyTitle;

  /// No description provided for @quranEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified Arabic text and translations have not been bundled yet.'**
  String get quranEmptySubtitle;

  /// No description provided for @quranContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get quranContinueTitle;

  /// No description provided for @quranBookmarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get quranBookmarkTitle;

  /// No description provided for @quranSurahPosition.
  ///
  /// In en, this message translates to:
  /// **'Surah {surah}, Ayah {ayah}'**
  String quranSurahPosition(String surah, String ayah);

  /// No description provided for @quranAyahCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ayahs'**
  String quranAyahCount(String count);

  /// No description provided for @quranSurahNotFound.
  ///
  /// In en, this message translates to:
  /// **'Surah content is not available yet.'**
  String get quranSurahNotFound;

  /// No description provided for @quranDecreaseFont.
  ///
  /// In en, this message translates to:
  /// **'Decrease font size'**
  String get quranDecreaseFont;

  /// No description provided for @quranIncreaseFont.
  ///
  /// In en, this message translates to:
  /// **'Increase font size'**
  String get quranIncreaseFont;

  /// No description provided for @quranToggleTranslation.
  ///
  /// In en, this message translates to:
  /// **'Toggle translation'**
  String get quranToggleTranslation;

  /// No description provided for @quranBookmarkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bookmark ayah'**
  String get quranBookmarkTooltip;

  /// No description provided for @homeDailyAyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Ayah of the Day'**
  String get homeDailyAyahTitle;

  /// No description provided for @homeReadSurahAction.
  ///
  /// In en, this message translates to:
  /// **'Read surah'**
  String get homeReadSurahAction;

  /// No description provided for @homeShareAyahAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get homeShareAyahAction;

  /// No description provided for @shareAyahSignature.
  ///
  /// In en, this message translates to:
  /// **'Mîkat'**
  String get shareAyahSignature;

  /// No description provided for @settingsHijriAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment (days)'**
  String get settingsHijriAdjustment;

  /// No description provided for @dhikrTargetFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get dhikrTargetFree;

  /// No description provided for @dhikrVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get dhikrVibration;

  /// No description provided for @dhikrResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get dhikrResetAction;

  /// No description provided for @dhikrResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset counter?'**
  String get dhikrResetDialogTitle;

  /// No description provided for @dhikrResetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your current dhikr count will be set back to zero.'**
  String get dhikrResetDialogBody;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @holyDaysEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Holy days not added yet'**
  String get holyDaysEmptyTitle;

  /// No description provided for @holyDaysEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified Diyanet holy day dates have not been bundled yet.'**
  String get holyDaysEmptySubtitle;

  /// No description provided for @travelEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel content not added yet'**
  String get travelEmptyTitle;

  /// No description provided for @travelEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified travel duas and seferilik notes have not been bundled yet.'**
  String get travelEmptySubtitle;

  /// No description provided for @travelDuasSection.
  ///
  /// In en, this message translates to:
  /// **'Travel Duas'**
  String get travelDuasSection;

  /// No description provided for @travelSeferilikSection.
  ///
  /// In en, this message translates to:
  /// **'Seferilik Notes'**
  String get travelSeferilikSection;

  /// No description provided for @ramadanModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Mode'**
  String get ramadanModeTitle;

  /// No description provided for @ramadanModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get ramadanModeAuto;

  /// No description provided for @ramadanModeOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get ramadanModeOn;

  /// No description provided for @ramadanModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get ramadanModeOff;

  /// No description provided for @ramadanIftarLabel.
  ///
  /// In en, this message translates to:
  /// **'Time to Iftar'**
  String get ramadanIftarLabel;

  /// No description provided for @ramadanSuhoorLabel.
  ///
  /// In en, this message translates to:
  /// **'Time to Suhoor end'**
  String get ramadanSuhoorLabel;

  /// No description provided for @notifRamadanToggle.
  ///
  /// In en, this message translates to:
  /// **'Iftar and Suhoor reminders'**
  String get notifRamadanToggle;

  /// No description provided for @notifRamadanSuhoorTitle.
  ///
  /// In en, this message translates to:
  /// **'Suhoor Reminder'**
  String get notifRamadanSuhoorTitle;

  /// No description provided for @notifRamadanSuhoorBody.
  ///
  /// In en, this message translates to:
  /// **'30 min until Fajr in {city}.'**
  String notifRamadanSuhoorBody(String city);

  /// No description provided for @notifRamadanIftarTitle.
  ///
  /// In en, this message translates to:
  /// **'Iftar Time'**
  String get notifRamadanIftarTitle;

  /// No description provided for @notifRamadanIftarBody.
  ///
  /// In en, this message translates to:
  /// **'Maghrib has entered in {city}.'**
  String notifRamadanIftarBody(Object city);

  /// No description provided for @settingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Ads'**
  String get settingsPrivacySection;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Summary of data, location, and ad usage'**
  String get privacyPolicySubtitle;

  /// No description provided for @adConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Ad Consent Preferences'**
  String get adConsentTitle;

  /// No description provided for @adConsentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage GDPR / privacy consent choices'**
  String get adConsentSubtitle;

  /// No description provided for @adConsentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Privacy preferences updated.'**
  String get adConsentUpdated;

  /// No description provided for @adConsentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Privacy options form is currently unavailable.'**
  String get adConsentUnavailable;

  /// No description provided for @privacySectionOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline & On-Device Storage'**
  String get privacySectionOfflineTitle;

  /// No description provided for @privacySectionOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Mîkat requires no account and sends no personal data to developer servers. Preferences, dhikr counts, and bookmarks stay on your device.'**
  String get privacySectionOfflineBody;

  /// No description provided for @privacySectionLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Usage'**
  String get privacySectionLocationTitle;

  /// No description provided for @privacySectionLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Approximate location is only used while the app is open to match the nearest bundled city offline. No background location tracking is performed.'**
  String get privacySectionLocationBody;

  /// No description provided for @privacySectionAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ads & Consent (AdMob & UMP)'**
  String get privacySectionAdsTitle;

  /// No description provided for @privacySectionAdsBody.
  ///
  /// In en, this message translates to:
  /// **'Banner ads appear only at the bottom of Home and Tools screens. There are no ads on Quran, Qibla, Dhikr, Calendar, Holy Days, or Travel screens.'**
  String get privacySectionAdsBody;

  /// No description provided for @privacySectionContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Control & Contact'**
  String get privacySectionContactTitle;

  /// No description provided for @privacySectionContactBody.
  ///
  /// In en, this message translates to:
  /// **'You can clear local app data from device settings or update your ad consent preferences anytime from Settings.'**
  String get privacySectionContactBody;

  /// No description provided for @sourcesLicensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources & Licenses'**
  String get sourcesLicensesTitle;

  /// No description provided for @sourcesLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Data attributions, open-source licenses, and contact'**
  String get sourcesLicensesSubtitle;

  /// No description provided for @sourcesGeoNamesTitle.
  ///
  /// In en, this message translates to:
  /// **'City Dataset (GeoNames)'**
  String get sourcesGeoNamesTitle;

  /// No description provided for @sourcesGeoNamesBody.
  ///
  /// In en, this message translates to:
  /// **'Offline city matching uses city coordinates and IANA timezone data attributed to GeoNames (CC BY 4.0).'**
  String get sourcesGeoNamesBody;

  /// No description provided for @sourcesPrayerCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Calculation & Calendar'**
  String get sourcesPrayerCalcTitle;

  /// No description provided for @sourcesPrayerCalcBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are computed on-device using adhan_dart, with Hijri conversion and timezone support from open-source Dart packages.'**
  String get sourcesPrayerCalcBody;

  /// No description provided for @sourcesQuranNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran & Religious Texts'**
  String get sourcesQuranNoticeTitle;

  /// No description provided for @sourcesQuranNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Arabic Quran text: Tanzil Quran Text (v1.1, Copyright (C) 2007-2026 Tanzil Project, CC BY 3.0, https://tanzil.net — used verbatim). Turkish translation: Elmalılı Hamdi Yazır (Tanzil). English translation: Marmaduke Pickthall (1930, Tanzil).'**
  String get sourcesQuranNoticeBody;

  /// No description provided for @sourcesContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get sourcesContactTitle;

  /// No description provided for @sourcesContactBody.
  ///
  /// In en, this message translates to:
  /// **'Developer support contact details will be published on the Google Play store listing prior to release.'**
  String get sourcesContactBody;

  /// No description provided for @sourcesViewOpenSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'View Open-Source Licenses'**
  String get sourcesViewOpenSourceLicenses;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeSalam.
  ///
  /// In en, this message translates to:
  /// **'As-salamu alaykum'**
  String get homeSalam;

  /// No description provided for @homeUntilPrayer.
  ///
  /// In en, this message translates to:
  /// **'Until {prayer}'**
  String homeUntilPrayer(String prayer);

  /// No description provided for @homeQuickAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get homeQuickAccessTitle;

  /// No description provided for @homeAllPrayersAction.
  ///
  /// In en, this message translates to:
  /// **'All Times'**
  String get homeAllPrayersAction;

  /// No description provided for @homeAllPrayersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule & Karahah'**
  String get homeAllPrayersSubtitle;

  /// No description provided for @homeTapForAllPrayers.
  ///
  /// In en, this message translates to:
  /// **'View all prayer times'**
  String get homeTapForAllPrayers;

  /// No description provided for @prayerTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Prayer Times'**
  String get prayerTimesTitle;

  /// No description provided for @prayerNextBadge.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get prayerNextBadge;

  /// No description provided for @prayerPassedBadge.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get prayerPassedBadge;

  /// No description provided for @prayerNextActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Active Prayer'**
  String get prayerNextActiveLabel;

  /// No description provided for @kerahatLegendBody.
  ///
  /// In en, this message translates to:
  /// **'Voluntary prayers are discouraged during the three solar transition windows marked below in Champagne Gold.'**
  String get kerahatLegendBody;

  /// No description provided for @kerahatAfterSunriseTitle.
  ///
  /// In en, this message translates to:
  /// **'Karahah • Post-Sunrise'**
  String get kerahatAfterSunriseTitle;

  /// No description provided for @kerahatAfterSunriseDesc.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min after Sunrise'**
  String kerahatAfterSunriseDesc(int minutes);

  /// No description provided for @kerahatBeforeDhuhrTitle.
  ///
  /// In en, this message translates to:
  /// **'Karahah • Solar Zenith'**
  String get kerahatBeforeDhuhrTitle;

  /// No description provided for @kerahatBeforeDhuhrDesc.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before Dhuhr'**
  String kerahatBeforeDhuhrDesc(int minutes);

  /// No description provided for @kerahatBeforeMaghribTitle.
  ///
  /// In en, this message translates to:
  /// **'Karahah • Pre-Maghrib'**
  String get kerahatBeforeMaghribTitle;

  /// No description provided for @kerahatBeforeMaghribDesc.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before Maghrib'**
  String kerahatBeforeMaghribDesc(int minutes);

  /// No description provided for @prayerInDuration.
  ///
  /// In en, this message translates to:
  /// **'in {duration}'**
  String prayerInDuration(String duration);

  /// No description provided for @notifLockScreenVerseToggle.
  ///
  /// In en, this message translates to:
  /// **'Daily Verse on Lock Screen'**
  String get notifLockScreenVerseToggle;

  /// No description provided for @notifLockScreenVerseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows today\'s verse via Android lock screen notification & widget'**
  String get notifLockScreenVerseSubtitle;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get navQuickActions;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Mîkat'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your calm, offline companion for prayer times, Qibla, and Al-Quran.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For accurate prayer times & Qibla angle'**
  String get onboardingLocationSubtitle;

  /// No description provided for @onboardingNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onboardingNotificationsTitle;

  /// No description provided for @onboardingNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For prayer times & daily reminders'**
  String get onboardingNotificationsSubtitle;

  /// No description provided for @onboardingAllowButton.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get onboardingAllowButton;

  /// No description provided for @onboardingEnableButton.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get onboardingEnableButton;

  /// No description provided for @onboardingEnabledChip.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get onboardingEnabledChip;

  /// No description provided for @onboardingManualCityDivider.
  ///
  /// In en, this message translates to:
  /// **'Or select city manually'**
  String get onboardingManualCityDivider;

  /// No description provided for @onboardingCitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search city, e.g. Istanbul, London'**
  String get onboardingCitySearchHint;

  /// No description provided for @onboardingContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinueAction;

  /// No description provided for @onboardingSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipAction;

  /// No description provided for @mosquesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Mosques'**
  String get mosquesTitle;

  /// No description provided for @mosquesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open your device\'s maps app centered on your active location to find nearby mosques.'**
  String get mosquesSubtitle;

  /// No description provided for @mosquesPresetMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get mosquesPresetMosque;

  /// No description provided for @mosquesPresetMasjid.
  ///
  /// In en, this message translates to:
  /// **'Masjid'**
  String get mosquesPresetMasjid;

  /// No description provided for @mosquesPresetFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday Mosque'**
  String get mosquesPresetFriday;

  /// No description provided for @mosquesOpenMapsButton.
  ///
  /// In en, this message translates to:
  /// **'Search in Maps'**
  String get mosquesOpenMapsButton;

  /// No description provided for @mosquesNoLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'No location selected yet'**
  String get mosquesNoLocationTitle;

  /// No description provided for @mosquesNoLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a city first for accurate nearby results, or launch a general map search.'**
  String get mosquesNoLocationSubtitle;

  /// No description provided for @mosquesCoordinatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Location: {city} ({lat}, {lng})'**
  String mosquesCoordinatesLabel(String city, String lat, String lng);

  /// No description provided for @mosquesLaunchError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the maps app.'**
  String get mosquesLaunchError;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learnTitle;

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step offline wudu & prayer guide'**
  String get learnSubtitle;

  /// No description provided for @learnAllTab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get learnAllTab;

  /// No description provided for @learnWuduTab.
  ///
  /// In en, this message translates to:
  /// **'Wudu'**
  String get learnWuduTab;

  /// No description provided for @learnPrayerTab.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get learnPrayerTab;

  /// No description provided for @learnEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified guide pending'**
  String get learnEmptyTitle;

  /// No description provided for @learnEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Wudu and prayer guide steps will appear here offline once verified from official Diyanet sources.'**
  String get learnEmptyBody;

  /// No description provided for @learnStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String learnStepProgress(int current, int total);

  /// No description provided for @learnPercentCompleted.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Completed'**
  String learnPercentCompleted(int percent);

  /// No description provided for @learnPreviousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get learnPreviousStep;

  /// No description provided for @learnNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get learnNextStep;

  /// No description provided for @learnFinishStep.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get learnFinishStep;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileAccountFreeNote.
  ///
  /// In en, this message translates to:
  /// **'Account-free local profile • Stored only on your device'**
  String get profileAccountFreeNote;

  /// No description provided for @profileGuestName.
  ///
  /// In en, this message translates to:
  /// **'Mîkat Traveler'**
  String get profileGuestName;

  /// No description provided for @profileEditNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get profileEditNameTitle;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get profileNameHint;

  /// No description provided for @profileSaveNameAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSaveNameAction;

  /// No description provided for @profileStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Summary'**
  String get profileStatsTitle;

  /// No description provided for @profileStatBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get profileStatBookmarks;

  /// No description provided for @profileStatLastRead.
  ///
  /// In en, this message translates to:
  /// **'Last Read'**
  String get profileStatLastRead;

  /// No description provided for @profileStatDhikr.
  ///
  /// In en, this message translates to:
  /// **'Dhikr'**
  String get profileStatDhikr;

  /// No description provided for @profileNoReadingYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get profileNoReadingYet;

  /// No description provided for @profileSettingsSection.
  ///
  /// In en, this message translates to:
  /// **'Settings & Preferences'**
  String get profileSettingsSection;

  /// No description provided for @profileOpenAllSettings.
  ///
  /// In en, this message translates to:
  /// **'Open All Settings'**
  String get profileOpenAllSettings;

  /// No description provided for @profileReplayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Replay Initial Setup'**
  String get profileReplayOnboarding;

  /// No description provided for @sourcesLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Wudu & Prayer Guide'**
  String get sourcesLearnTitle;

  /// No description provided for @sourcesLearnBody.
  ///
  /// In en, this message translates to:
  /// **'Wudu, tayammum, and step-by-step prayer guide content is sourced from the Presidency of Religious Affairs of Türkiye Prayer Portal (namaz.diyanet.gov.tr), translated into English for convenience.'**
  String get sourcesLearnBody;

  /// No description provided for @sourcesTravelTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel Duas & Seferilik Rulings'**
  String get sourcesTravelTitle;

  /// No description provided for @sourcesTravelBody.
  ///
  /// In en, this message translates to:
  /// **'Travel duas are sourced from Diyanet Hadislerle Islam (Vol. 7, p. 521) and Quran (43:13-14); seferilik rulings and madhab differences are sourced from the High Council of Religious Affairs (kurul.diyanet.gov.tr), translated into English for convenience.'**
  String get sourcesTravelBody;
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
