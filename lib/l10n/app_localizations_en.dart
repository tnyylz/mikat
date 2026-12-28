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

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi al-Thani';

  @override
  String get hijriMonth5 => 'Jumada al-Ula';

  @override
  String get hijriMonth6 => 'Jumada al-Akhirah';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Sha\'ban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhu al-Qi\'dah';

  @override
  String get hijriMonth12 => 'Dhu al-Hijjah';

  @override
  String get homeNoLocationTitle => 'Select Your Location';

  @override
  String get homeNoLocationSubtitle =>
      'Choose your city or use approximate location to calculate prayer times offline.';

  @override
  String get homeSelectLocationAction => 'Choose location';

  @override
  String homeNextPrayerLabel(String prayer) {
    return 'Next: $prayer';
  }

  @override
  String get homeTomorrowTag => 'Tomorrow';

  @override
  String get homeKerahatSectionTitle => 'Kerahat Windows';

  @override
  String get settingsPrayerSection => 'Location & Prayer Times';

  @override
  String get settingsLocation => 'Location';

  @override
  String get settingsLocationNotSet => 'Not selected';

  @override
  String get settingsLocationSourceGps => 'Approximate GPS';

  @override
  String get settingsLocationSourceManual => 'Manual selection';

  @override
  String get settingsCalculation => 'Calculation Settings';

  @override
  String get calcMethodSection => 'Calculation Method';

  @override
  String get calcMethodAuto => 'Automatic (by country)';

  @override
  String get calcMethodTurkiye => 'Türkiye (Diyanet approx.)';

  @override
  String get calcMethodMwl => 'Muslim World League';

  @override
  String get calcMethodNorthAmerica => 'North America (ISNA)';

  @override
  String get calcMethodUmmAlQura => 'Umm al-Qura (Makkah)';

  @override
  String get calcMethodEgyptian => 'Egyptian General Authority';

  @override
  String get calcMethodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get calcMethodDubai => 'Dubai';

  @override
  String get calcMethodKuwait => 'Kuwait';

  @override
  String get calcMethodQatar => 'Qatar';

  @override
  String get calcMethodSingapore => 'Singapore';

  @override
  String get calcTurkiyeApproximateNote =>
      'The Türkiye method approximates official Diyanet times; use minute offsets below if needed.';

  @override
  String get calcAsrSection => 'Asr Calculation';

  @override
  String get calcAsrStandard => 'Standard (Shafi\'i, Maliki, Hanbali)';

  @override
  String get calcAsrHanafi => 'Hanafi';

  @override
  String get calcAdjustmentsSection => 'Manual Adjustments (±30 min)';

  @override
  String get calcResetAdjustments => 'Reset adjustments';

  @override
  String calcMinutesShort(String minutes) {
    return '$minutes min';
  }

  @override
  String get qiblaNoLocationSubtitle =>
      'Choose your city or approximate location to calculate the Qibla bearing.';

  @override
  String get qiblaBearingLabel => 'Qibla angle (True North)';

  @override
  String get qiblaDeclinationLabel => 'Magnetic declination';

  @override
  String get qiblaAlignedLabel => 'Facing Qibla';

  @override
  String get qiblaCalibrationWarning =>
      'Low compass accuracy. Calibrate by moving your phone in a figure-8.';

  @override
  String get qiblaNoSensorTitle => 'Compass sensor unavailable';

  @override
  String get qiblaNoSensorSubtitle =>
      'Showing Qibla angle from True North only.';

  @override
  String get qiblaNorthShort => 'N';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle =>
      '7-day schedule & Friday reminder';

  @override
  String get notifPermissionsTitle => 'Notification Permissions';

  @override
  String get notifPermissionNotificationsDenied =>
      'Notification permission is off. Prayer alerts will not appear until you grant permission.';

  @override
  String get notifPermissionExactDenied =>
      'Exact alarm permission is off. Notifications may arrive a few minutes late under battery optimization.';

  @override
  String get notifPermissionAllGranted =>
      'Notifications and exact alarms are enabled for 7-day scheduling.';

  @override
  String get notifRequestPermissionsButton =>
      'Allow notifications & exact alarms';

  @override
  String get notifPrayersSection => 'Prayer Notifications';

  @override
  String get notifOffsetOnTime => 'On time';

  @override
  String get notifOffset15Min => '15 min before';

  @override
  String get notifOffset30Min => '30 min before';

  @override
  String get notifFridaySection => 'Friday Reminder';

  @override
  String get notifFridayToggle => 'Friday reminder (Surah Al-Kahf)';

  @override
  String notifFridayMinutesBefore(String minutes) {
    return '$minutes min before Dhuhr';
  }

  @override
  String notifPrayerOnTimeTitle(String prayer) {
    return '$prayer time';
  }

  @override
  String notifPrayerOnTimeBody(String city) {
    return 'It is time for prayer in $city.';
  }

  @override
  String notifPrayerBeforeTitle(String prayer, String minutes) {
    return '$prayer in $minutes min';
  }

  @override
  String notifPrayerBeforeBody(String city) {
    return 'Upcoming prayer time in $city.';
  }

  @override
  String get notifFridayTitle => 'Friday Reminder';

  @override
  String get notifFridayBody => 'Tap to open the Quran (Surah Al-Kahf).';

  @override
  String get quranEmptyTitle => 'Quran data not added yet';

  @override
  String get quranEmptySubtitle =>
      'Verified Arabic text and translations have not been bundled yet.';

  @override
  String get quranContinueTitle => 'Continue reading';

  @override
  String get quranBookmarkTitle => 'Bookmark';

  @override
  String quranSurahPosition(String surah, String ayah) {
    return 'Surah $surah, Ayah $ayah';
  }

  @override
  String quranAyahCount(String count) {
    return '$count ayahs';
  }

  @override
  String get quranSurahNotFound => 'Surah content is not available yet.';

  @override
  String get quranDecreaseFont => 'Decrease font size';

  @override
  String get quranIncreaseFont => 'Increase font size';

  @override
  String get quranToggleTranslation => 'Toggle translation';

  @override
  String get quranBookmarkTooltip => 'Bookmark ayah';

  @override
  String get homeDailyAyahTitle => 'Ayah of the Day';

  @override
  String get homeReadSurahAction => 'Read surah';

  @override
  String get homeShareAyahAction => 'Share';

  @override
  String get shareAyahSignature => 'Mîkat';

  @override
  String get settingsHijriAdjustment => 'Hijri date adjustment (days)';

  @override
  String get dhikrTargetFree => 'Free';

  @override
  String get dhikrVibration => 'Vibration';

  @override
  String get dhikrResetAction => 'Reset';

  @override
  String get dhikrResetDialogTitle => 'Reset counter?';

  @override
  String get dhikrResetDialogBody =>
      'Your current dhikr count will be set back to zero.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get holyDaysEmptyTitle => 'Holy days not added yet';

  @override
  String get holyDaysEmptySubtitle =>
      'Verified Diyanet holy day dates have not been bundled yet.';

  @override
  String get travelEmptyTitle => 'Travel content not added yet';

  @override
  String get travelEmptySubtitle =>
      'Verified travel duas and seferilik notes have not been bundled yet.';

  @override
  String get travelDuasSection => 'Travel Duas';

  @override
  String get travelSeferilikSection => 'Seferilik Notes';

  @override
  String get ramadanModeTitle => 'Ramadan Mode';

  @override
  String get ramadanModeAuto => 'Auto';

  @override
  String get ramadanModeOn => 'On';

  @override
  String get ramadanModeOff => 'Off';

  @override
  String get ramadanIftarLabel => 'Time to Iftar';

  @override
  String get ramadanSuhoorLabel => 'Time to Suhoor end';

  @override
  String get notifRamadanToggle => 'Iftar and Suhoor reminders';

  @override
  String get notifRamadanSuhoorTitle => 'Suhoor Reminder';

  @override
  String notifRamadanSuhoorBody(String city) {
    return '30 min until Fajr in $city.';
  }

  @override
  String get notifRamadanIftarTitle => 'Iftar Time';

  @override
  String notifRamadanIftarBody(Object city) {
    return 'Maghrib has entered in $city.';
  }

  @override
  String get settingsPrivacySection => 'Privacy & Ads';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicySubtitle => 'Summary of data, location, and ad usage';

  @override
  String get adConsentTitle => 'Ad Consent Preferences';

  @override
  String get adConsentSubtitle => 'Manage GDPR / privacy consent choices';

  @override
  String get adConsentUpdated => 'Privacy preferences updated.';

  @override
  String get adConsentUnavailable =>
      'Privacy options form is currently unavailable.';

  @override
  String get privacySectionOfflineTitle => 'Offline & On-Device Storage';

  @override
  String get privacySectionOfflineBody =>
      'Mîkat requires no account and sends no personal data to developer servers. Preferences, dhikr counts, and bookmarks stay on your device.';

  @override
  String get privacySectionLocationTitle => 'Location Usage';

  @override
  String get privacySectionLocationBody =>
      'Approximate location is only used while the app is open to match the nearest bundled city offline. No background location tracking is performed.';

  @override
  String get privacySectionAdsTitle => 'Ads & Consent (AdMob & UMP)';

  @override
  String get privacySectionAdsBody =>
      'Banner ads appear only at the bottom of Home and Tools screens. There are no ads on Quran, Qibla, Dhikr, Calendar, Holy Days, or Travel screens.';

  @override
  String get privacySectionContactTitle => 'Data Control & Contact';

  @override
  String get privacySectionContactBody =>
      'You can clear local app data from device settings or update your ad consent preferences anytime from Settings.';

  @override
  String get sourcesLicensesTitle => 'Sources & Licenses';

  @override
  String get sourcesLicensesSubtitle =>
      'Data attributions, open-source licenses, and contact';

  @override
  String get sourcesGeoNamesTitle => 'City Dataset (GeoNames)';

  @override
  String get sourcesGeoNamesBody =>
      'Offline city matching uses city coordinates and IANA timezone data attributed to GeoNames (CC BY 4.0).';

  @override
  String get sourcesPrayerCalcTitle => 'Prayer Calculation & Calendar';

  @override
  String get sourcesPrayerCalcBody =>
      'Prayer times are computed on-device using adhan_dart, with Hijri conversion and timezone support from open-source Dart packages.';

  @override
  String get sourcesQuranNoticeTitle => 'Quran & Religious Texts';

  @override
  String get sourcesQuranNoticeBody =>
      'Arabic Quran text: Tanzil Quran Text (v1.1, Copyright (C) 2007-2026 Tanzil Project, CC BY 3.0, https://tanzil.net — used verbatim). Turkish translation: Elmalılı Hamdi Yazır (Tanzil). English translation: Marmaduke Pickthall (1930, Tanzil).';

  @override
  String get sourcesContactTitle => 'Contact';

  @override
  String get sourcesContactBody =>
      'Developer support contact details will be published on the Google Play store listing prior to release.';

  @override
  String get sourcesViewOpenSourceLicenses => 'View Open-Source Licenses';

  @override
  String get homeGreetingMorning => 'Good Morning';

  @override
  String get homeGreetingAfternoon => 'Good Afternoon';

  @override
  String get homeGreetingEvening => 'Good Evening';

  @override
  String get homeSalam => 'As-salamu alaykum';

  @override
  String homeUntilPrayer(String prayer) {
    return 'Until $prayer';
  }

  @override
  String get homeQuickAccessTitle => 'Quick Access';

  @override
  String get homeAllPrayersAction => 'All Times';

  @override
  String get homeAllPrayersSubtitle => 'Schedule & Karahah';

  @override
  String get homeTapForAllPrayers => 'View all prayer times';

  @override
  String get prayerTimesTitle => 'Daily Prayer Times';

  @override
  String get prayerNextBadge => 'Next';

  @override
  String get prayerPassedBadge => 'Passed';

  @override
  String get prayerNextActiveLabel => 'Next Active Prayer';

  @override
  String get kerahatLegendBody =>
      'Voluntary prayers are discouraged during the three solar transition windows marked below in Champagne Gold.';

  @override
  String get kerahatAfterSunriseTitle => 'Karahah • Post-Sunrise';

  @override
  String kerahatAfterSunriseDesc(int minutes) {
    return '$minutes min after Sunrise';
  }

  @override
  String get kerahatBeforeDhuhrTitle => 'Karahah • Solar Zenith';

  @override
  String kerahatBeforeDhuhrDesc(int minutes) {
    return '$minutes min before Dhuhr';
  }

  @override
  String get kerahatBeforeMaghribTitle => 'Karahah • Pre-Maghrib';

  @override
  String kerahatBeforeMaghribDesc(int minutes) {
    return '$minutes min before Maghrib';
  }

  @override
  String prayerInDuration(String duration) {
    return 'in $duration';
  }

  @override
  String get notifLockScreenVerseToggle => 'Daily Verse on Lock Screen';

  @override
  String get notifLockScreenVerseSubtitle =>
      'Shows today\'s verse via Android lock screen notification & widget';

  @override
  String get navLearn => 'Learn';

  @override
  String get navProfile => 'Profile';

  @override
  String get navQuickActions => 'Quick Actions';

  @override
  String get onboardingTitle => 'Welcome to Mîkat';

  @override
  String get onboardingSubtitle =>
      'Your calm, offline companion for prayer times, Qibla, and Al-Quran.';

  @override
  String get onboardingLocationTitle => 'Location Access';

  @override
  String get onboardingLocationSubtitle =>
      'For accurate prayer times & Qibla angle';

  @override
  String get onboardingNotificationsTitle => 'Notifications';

  @override
  String get onboardingNotificationsSubtitle =>
      'For prayer times & daily reminders';

  @override
  String get onboardingAllowButton => 'Allow';

  @override
  String get onboardingEnableButton => 'Enable';

  @override
  String get onboardingEnabledChip => 'Enabled';

  @override
  String get onboardingManualCityDivider => 'Or select city manually';

  @override
  String get onboardingCitySearchHint => 'Search city, e.g. Istanbul, London';

  @override
  String get onboardingContinueAction => 'Continue';

  @override
  String get onboardingSkipAction => 'Skip for now';

  @override
  String get mosquesTitle => 'Nearby Mosques';

  @override
  String get mosquesSubtitle =>
      'Open your device\'s maps app centered on your active location to find nearby mosques.';

  @override
  String get mosquesPresetMosque => 'Mosque';

  @override
  String get mosquesPresetMasjid => 'Masjid';

  @override
  String get mosquesPresetFriday => 'Friday Mosque';

  @override
  String get mosquesOpenMapsButton => 'Search in Maps';

  @override
  String get mosquesNoLocationTitle => 'No location selected yet';

  @override
  String get mosquesNoLocationSubtitle =>
      'Choose a city first for accurate nearby results, or launch a general map search.';

  @override
  String mosquesCoordinatesLabel(String city, String lat, String lng) {
    return 'Location: $city ($lat, $lng)';
  }

  @override
  String get mosquesLaunchError => 'Could not open the maps app.';

  @override
  String get learnTitle => 'Learn';

  @override
  String get learnSubtitle => 'Step-by-step offline wudu & prayer guide';

  @override
  String get learnAllTab => 'All';

  @override
  String get learnWuduTab => 'Wudu';

  @override
  String get learnPrayerTab => 'Prayer';

  @override
  String get learnEmptyTitle => 'Verified guide pending';

  @override
  String get learnEmptyBody =>
      'Wudu and prayer guide steps will appear here offline once verified from official Diyanet sources.';

  @override
  String learnStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String learnPercentCompleted(int percent) {
    return '$percent% Completed';
  }

  @override
  String get learnPreviousStep => 'Previous';

  @override
  String get learnNextStep => 'Next';

  @override
  String get learnFinishStep => 'Done';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccountFreeNote =>
      'Account-free local profile • Stored only on your device';

  @override
  String get profileGuestName => 'Mîkat Traveler';

  @override
  String get profileEditNameTitle => 'Display Name';

  @override
  String get profileNameHint => 'Your name (optional)';

  @override
  String get profileSaveNameAction => 'Save';

  @override
  String get profileStatsTitle => 'Activity Summary';

  @override
  String get profileStatBookmarks => 'Bookmarks';

  @override
  String get profileStatLastRead => 'Last Read';

  @override
  String get profileStatDhikr => 'Dhikr';

  @override
  String get profileNoReadingYet => 'None yet';

  @override
  String get profileSettingsSection => 'Settings & Preferences';

  @override
  String get profileOpenAllSettings => 'Open All Settings';

  @override
  String get profileReplayOnboarding => 'Replay Initial Setup';

  @override
  String get sourcesLearnTitle => 'Wudu & Prayer Guide';

  @override
  String get sourcesLearnBody =>
      'Wudu, tayammum, and step-by-step prayer guide content is sourced from the Presidency of Religious Affairs of Türkiye Prayer Portal (namaz.diyanet.gov.tr), translated into English for convenience.';

  @override
  String get sourcesTravelTitle => 'Travel Duas & Seferilik Rulings';

  @override
  String get sourcesTravelBody =>
      'Travel duas are sourced from Diyanet Hadislerle Islam (Vol. 7, p. 521) and Quran (43:13-14); seferilik rulings and madhab differences are sourced from the High Council of Religious Affairs (kurul.diyanet.gov.tr), translated into English for convenience.';
}
