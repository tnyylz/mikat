// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Mîkat';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navQibla => 'Kıble';

  @override
  String get navQuran => 'Kur\'an';

  @override
  String get navTools => 'Araçlar';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get settingsAppearanceSection => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Cihaz dili';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get stateLoading => 'Yükleniyor...';

  @override
  String get stateErrorTitle => 'Bir hata oluştu';

  @override
  String get stateRetry => 'Tekrar dene';

  @override
  String get stateEmptyTitle => 'Henüz gösterilecek içerik yok';

  @override
  String get statePermissionRequiredTitle => 'İzin gerekiyor';

  @override
  String get stateGrantPermission => 'İzin ver';

  @override
  String get homePlaceholderSubtitle =>
      'Namaz vakitleri ve günün ayeti burada yer alacak.';

  @override
  String get qiblaPlaceholderSubtitle =>
      'Kıble pusulası ve açısı burada yer alacak.';

  @override
  String get quranPlaceholderSubtitle =>
      'Sure listesi ve okuma ekranı burada yer alacak.';

  @override
  String get toolsPlaceholderSubtitle =>
      'Günlük ibadet ve yolculuk için internetsiz araçlar.';

  @override
  String get toolsDhikr => 'Zikirmatik';

  @override
  String get toolsMonthlySchedule => 'Aylık çizelge';

  @override
  String get toolsHolyDays => 'Dini günler';

  @override
  String get toolsTravel => 'Yolculuk';

  @override
  String get locationPickerTitle => 'Konum Seçimi';

  @override
  String get locationRationaleTitle => 'Yaklaşık Konum';

  @override
  String get locationRationaleBody =>
      'Yaklaşık konumunuz yalnızca cihazınızda en yakın şehri bulmak, namaz vakitlerini ve kıble yönünü hesaplamak için kullanılır. Arka planda takip edilmez ve hiçbir sunucuya gönderilmez.';

  @override
  String get locationUseGpsButton => 'Yaklaşık konumu kullan';

  @override
  String get locationPermissionDeniedNotice =>
      'Konum erişimi kullanılamıyor. Şehrinizi aşağıdan arayarak elle seçebilirsiniz.';

  @override
  String get locationSearchHint => 'Şehir veya ülke ara...';

  @override
  String get locationNoResults => 'Eşleşen şehir bulunamadı.';

  @override
  String get locationGeoNamesAttribution =>
      'Şehir verisi: GeoNames (CC BY 4.0)';
}
