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

  @override
  String get prayerFajr => 'İmsak';

  @override
  String get prayerSunrise => 'Güneş';

  @override
  String get prayerDhuhr => 'Öğle';

  @override
  String get prayerAsr => 'İkindi';

  @override
  String get prayerMaghrib => 'Akşam';

  @override
  String get prayerIsha => 'Yatsı';

  @override
  String get hijriMonth1 => 'Muharrem';

  @override
  String get hijriMonth2 => 'Safer';

  @override
  String get hijriMonth3 => 'Rebîülevvel';

  @override
  String get hijriMonth4 => 'Rebîülâhir';

  @override
  String get hijriMonth5 => 'Cemâziyelevvel';

  @override
  String get hijriMonth6 => 'Cemâziyelâhir';

  @override
  String get hijriMonth7 => 'Recep';

  @override
  String get hijriMonth8 => 'Şaban';

  @override
  String get hijriMonth9 => 'Ramazan';

  @override
  String get hijriMonth10 => 'Şevval';

  @override
  String get hijriMonth11 => 'Zilkade';

  @override
  String get hijriMonth12 => 'Zilhicce';

  @override
  String get homeNoLocationTitle => 'Konumunuzu Seçin';

  @override
  String get homeNoLocationSubtitle =>
      'İnternetsiz namaz vakitlerini hesaplamak için yaklaşık konumunuzu kullanın veya şehrinizi seçin.';

  @override
  String get homeSelectLocationAction => 'Konum seç';

  @override
  String homeNextPrayerLabel(String prayer) {
    return 'Sıradaki vakit: $prayer';
  }

  @override
  String get homeTomorrowTag => 'Yarın';

  @override
  String get homeKerahatSectionTitle => 'Kerahat Vakitleri';

  @override
  String get settingsPrayerSection => 'Konum ve Namaz Vakitleri';

  @override
  String get settingsLocation => 'Konum';

  @override
  String get settingsLocationNotSet => 'Seçilmedi';

  @override
  String get settingsLocationSourceGps => 'Yaklaşık konum';

  @override
  String get settingsLocationSourceManual => 'Elle seçildi';

  @override
  String get settingsCalculation => 'Hesaplama Ayarları';

  @override
  String get calcMethodSection => 'Hesaplama Yöntemi';

  @override
  String get calcMethodAuto => 'Otomatik (ülkeye göre)';

  @override
  String get calcMethodTurkiye => 'Türkiye (Diyanet\'e yaklaşık)';

  @override
  String get calcMethodMwl => 'Muslim World League';

  @override
  String get calcMethodNorthAmerica => 'Kuzey Amerika (ISNA)';

  @override
  String get calcMethodUmmAlQura => 'Ümmü\'l-Kurâ (Mekke)';

  @override
  String get calcMethodEgyptian => 'Mısır Genel Kurumu';

  @override
  String get calcMethodKarachi => 'Karaçi İslami İlimler Üniversitesi';

  @override
  String get calcMethodDubai => 'Dubai';

  @override
  String get calcMethodKuwait => 'Kuveyt';

  @override
  String get calcMethodQatar => 'Katar';

  @override
  String get calcMethodSingapore => 'Singapur';

  @override
  String get calcTurkiyeApproximateNote =>
      'Türkiye yöntemi Diyanet vakitlerine yaklaşıktır; gerekirse aşağıdaki dakika düzeltmesini kullanabilirsiniz.';

  @override
  String get calcAsrSection => 'İkindi Hesabı';

  @override
  String get calcAsrStandard => 'Standart (Şâfiî, Mâlikî, Hanbelî)';

  @override
  String get calcAsrHanafi => 'Hanefî';

  @override
  String get calcAdjustmentsSection => 'Dakika Düzeltmeleri (±30 dk)';

  @override
  String get calcResetAdjustments => 'Düzeltmeleri sıfırla';

  @override
  String calcMinutesShort(String minutes) {
    return '$minutes dk';
  }

  @override
  String get qiblaNoLocationSubtitle =>
      'Kıble açısını hesaplamak için şehrinizi seçin veya yaklaşık konumunuzu kullanın.';

  @override
  String get qiblaBearingLabel => 'Kıble açısı (Gerçek kuzey)';

  @override
  String get qiblaDeclinationLabel => 'Manyetik sapma';

  @override
  String get qiblaAlignedLabel => 'Kıbleye dönük';

  @override
  String get qiblaCalibrationWarning =>
      'Pusula doğruluğu düşük. Telefonu 8 çizerek kalibre edin.';

  @override
  String get qiblaNoSensorTitle => 'Pusula sensörü bulunamadı';

  @override
  String get qiblaNoSensorSubtitle =>
      'Yalnızca gerçek kuzeye göre kıble açısı gösteriliyor.';

  @override
  String get qiblaNorthShort => 'K';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsNotificationsSubtitle =>
      '7 günlük plan ve Cuma hatırlatması';

  @override
  String get notifPermissionsTitle => 'Bildirim İzinleri';

  @override
  String get notifPermissionNotificationsDenied =>
      'Bildirim izni kapalı. İzin verilmedikçe vakit bildirimleri görünmez.';

  @override
  String get notifPermissionExactDenied =>
      'Tam zamanlı alarm izni kapalı. Pil tasarrufu nedeniyle bildirimler birkaç dakika gecikebilir.';

  @override
  String get notifPermissionAllGranted =>
      '7 günlük bildirim planlaması için bildirim ve tam zamanlı alarm izinleri açık.';

  @override
  String get notifRequestPermissionsButton => 'Bildirim ve alarm izni ver';

  @override
  String get notifPrayersSection => 'Vakit Bildirimleri';

  @override
  String get notifOffsetOnTime => 'Vaktinde';

  @override
  String get notifOffset15Min => '15 dk önce';

  @override
  String get notifOffset30Min => '30 dk önce';

  @override
  String get notifFridaySection => 'Cuma Hatırlatması';

  @override
  String get notifFridayToggle => 'Cuma hatırlatması (Kehf suresi)';

  @override
  String notifFridayMinutesBefore(String minutes) {
    return 'Öğle\'den $minutes dk önce';
  }

  @override
  String notifPrayerOnTimeTitle(String prayer) {
    return '$prayer vakti';
  }

  @override
  String notifPrayerOnTimeBody(String city) {
    return '$city için namaz vakti girdi.';
  }

  @override
  String notifPrayerBeforeTitle(String prayer, String minutes) {
    return '$prayer vaktine $minutes dk';
  }

  @override
  String notifPrayerBeforeBody(String city) {
    return '$city için yaklaşan vakit hatırlatması.';
  }

  @override
  String get notifFridayTitle => 'Cuma Hatırlatması';

  @override
  String get notifFridayBody =>
      'Kur\'an bölümünü (Kehf suresi) açmak için dokunun.';

  @override
  String get quranEmptyTitle => 'Kur\'an verisi henüz eklenmedi';

  @override
  String get quranEmptySubtitle =>
      'Doğrulanmış Arapça metin ve meal dosyaları henüz uygulamaya eklenmedi.';

  @override
  String get quranContinueTitle => 'Okumaya devam et';

  @override
  String get quranBookmarkTitle => 'Yer imi';

  @override
  String quranSurahPosition(String surah, String ayah) {
    return 'Sure $surah, Ayet $ayah';
  }

  @override
  String quranAyahCount(String count) {
    return '$count ayet';
  }

  @override
  String get quranSurahNotFound => 'Sure içeriği henüz eklenmedi.';

  @override
  String get quranDecreaseFont => 'Yazı boyutunu küçült';

  @override
  String get quranIncreaseFont => 'Yazı boyutunu büyüt';

  @override
  String get quranToggleTranslation => 'Meali aç/kapat';

  @override
  String get quranBookmarkTooltip => 'Ayete yer imi ekle';

  @override
  String get homeDailyAyahTitle => 'Günün Ayeti';

  @override
  String get homeReadSurahAction => 'Sureyi oku';

  @override
  String get homeShareAyahAction => 'Paylaş';

  @override
  String get shareAyahSignature => 'Mîkat';

  @override
  String get settingsHijriAdjustment => 'Hicri tarih düzeltmesi (gün)';

  @override
  String get dhikrTargetFree => 'Serbest';

  @override
  String get dhikrVibration => 'Titreşim';

  @override
  String get dhikrResetAction => 'Sıfırla';

  @override
  String get dhikrResetDialogTitle => 'Sayaç sıfırlansın mı?';

  @override
  String get dhikrResetDialogBody =>
      'Mevcut zikir sayacınız sıfıra indirilecek.';

  @override
  String get commonCancel => 'İptal';

  @override
  String get holyDaysEmptyTitle => 'Dini günler henüz eklenmedi';

  @override
  String get holyDaysEmptySubtitle =>
      'Doğrulanmış Diyanet dini gün tarihleri henüz uygulamaya eklenmedi.';

  @override
  String get travelEmptyTitle => 'Yolculuk içeriği henüz eklenmedi';

  @override
  String get travelEmptySubtitle =>
      'Doğrulanmış yolculuk duaları ve seferilik bilgileri henüz eklenmedi.';

  @override
  String get travelDuasSection => 'Yolculuk Duaları';

  @override
  String get travelSeferilikSection => 'Seferilik Bilgisi';

  @override
  String get ramadanModeTitle => 'Ramazan Modu';

  @override
  String get ramadanModeAuto => 'Otomatik';

  @override
  String get ramadanModeOn => 'Açık';

  @override
  String get ramadanModeOff => 'Kapalı';

  @override
  String get ramadanIftarLabel => 'İftara kalan süre';

  @override
  String get ramadanSuhoorLabel => 'Sahurun bitişine';

  @override
  String get notifRamadanToggle => 'İftar ve sahur hatırlatması';

  @override
  String get notifRamadanSuhoorTitle => 'Sahur Hatırlatması';

  @override
  String notifRamadanSuhoorBody(String city) {
    return '$city için İmsak vaktine 30 dk kaldı.';
  }

  @override
  String get notifRamadanIftarTitle => 'İftar Vakti';

  @override
  String notifRamadanIftarBody(Object city) {
    return '$city için Akşam vakti girdi.';
  }

  @override
  String get settingsPrivacySection => 'Gizlilik ve Reklam';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get privacyPolicySubtitle => 'Veri kullanımı, konum ve reklam özeti';

  @override
  String get adConsentTitle => 'Reklam İzni Tercihleri';

  @override
  String get adConsentSubtitle => 'KVKK / GDPR onay formunu yönet';

  @override
  String get adConsentUpdated => 'Gizlilik tercihleri güncellendi.';

  @override
  String get adConsentUnavailable =>
      'Gizlilik tercih formu şu anda kullanılamıyor.';

  @override
  String get privacySectionOfflineTitle => 'Cihaz İçi ve İnternetsiz Çalışma';

  @override
  String get privacySectionOfflineBody =>
      'Mîkat üyelik gerektirmez ve geliştirici sunucusuna kişisel veri göndermez. Ayarlarınız, zikir sayacınız ve yer imleriniz yalnızca cihazınızda saklanır.';

  @override
  String get privacySectionLocationTitle => 'Konum Kullanımı';

  @override
  String get privacySectionLocationBody =>
      'Konum izni yalnızca uygulama açıkken en yakın şehri çevrimdışı bulmak için kullanılır. Arka planda konum takibi yapılmaz.';

  @override
  String get privacySectionAdsTitle => 'Reklamlar ve Onay (AdMob & UMP)';

  @override
  String get privacySectionAdsBody =>
      'Banner reklamları yalnızca Ana Sayfa ve Araçlar ekranlarının altında yer alır. Kur\'an, Kıble, Zikirmatik, Takvim, Dini Günler ve Yolculuk ekranlarında reklam yoktur.';

  @override
  String get privacySectionContactTitle => 'Veri Silme ve İletişim';

  @override
  String get privacySectionContactBody =>
      'Uygulama verilerini cihaz ayarlarından temizleyebilir veya reklam onay tercihlerinizi Ayarlar ekranından istediğiniz zaman değiştirebilirsiniz.';

  @override
  String get sourcesLicensesTitle => 'Kaynaklar ve Lisanslar';

  @override
  String get sourcesLicensesSubtitle =>
      'Veri atıfları, açık kaynak lisanslar ve iletişim';

  @override
  String get sourcesGeoNamesTitle => 'Şehir Veritabanı (GeoNames)';

  @override
  String get sourcesGeoNamesBody =>
      'Çevrimdışı şehir eşleştirmesi için GeoNames (CC BY 4.0) şehir ve saat dilimi verileri kullanılmaktadır.';

  @override
  String get sourcesPrayerCalcTitle => 'Vakit Hesabı ve Takvim';

  @override
  String get sourcesPrayerCalcBody =>
      'Namaz vakitleri cihazda adhan_dart ile hesaplanır; hicri tarih dönüşümü ve zaman dilimi desteği açık kaynak Dart paketleriyle sağlanır.';

  @override
  String get sourcesQuranNoticeTitle => 'Kur\'an ve Dini Metinler';

  @override
  String get sourcesQuranNoticeBody =>
      'Kur\'an Arapça metni: Tanzil Quran Text (v1.1, Copyright (C) 2007-2026 Tanzil Project, CC BY 3.0, https://tanzil.net — metin değiştirilmeden kullanılmıştır). Türkçe meal: Elmalılı Hamdi Yazır (Tanzil). İngilizce meal: Marmaduke Pickthall (1930, Tanzil).';

  @override
  String get sourcesContactTitle => 'İletişim';

  @override
  String get sourcesContactBody =>
      'Geri bildirim ve destek için Google Play mağaza sayfasındaki geliştirici iletişim e-postası yayın öncesi eklenecektir.';

  @override
  String get sourcesViewOpenSourceLicenses => 'Açık Kaynak Lisanslarını Gör';

  @override
  String get homeGreetingMorning => 'Günaydın';

  @override
  String get homeGreetingAfternoon => 'İyi Günler';

  @override
  String get homeGreetingEvening => 'İyi Akşamlar';

  @override
  String get homeSalam => 'Selamünaleyküm';

  @override
  String homeUntilPrayer(String prayer) {
    return '$prayer vaktine kadar';
  }

  @override
  String get homeQuickAccessTitle => 'Hızlı Erişim';

  @override
  String get homeAllPrayersAction => 'Tüm Vakitler';

  @override
  String get homeAllPrayersSubtitle => 'Kerahat ve Bildirimler';

  @override
  String get homeTapForAllPrayers => 'Tüm vakitleri gör';

  @override
  String get prayerTimesTitle => 'Günlük Namaz Vakitleri';

  @override
  String get prayerNextBadge => 'Sıradaki';

  @override
  String get prayerPassedBadge => 'Geçti';

  @override
  String get prayerNextActiveLabel => 'Sıradaki Aktif Vakit';

  @override
  String get kerahatLegendBody =>
      'Aşağıda şampanya tonunda işaretlenen üç güneş geçiş aralığında nafile namaz kılmak mekruhtur.';

  @override
  String get kerahatAfterSunriseTitle => 'Kerahat • İşrak Öncesi';

  @override
  String kerahatAfterSunriseDesc(int minutes) {
    return 'Güneş doğuşundan sonra $minutes dk';
  }

  @override
  String get kerahatBeforeDhuhrTitle => 'Kerahat • İstiva (Zeval)';

  @override
  String kerahatBeforeDhuhrDesc(int minutes) {
    return 'Öğle vaktinden $minutes dk önce';
  }

  @override
  String get kerahatBeforeMaghribTitle => 'Kerahat • İsfirar';

  @override
  String kerahatBeforeMaghribDesc(int minutes) {
    return 'Akşam vaktinden $minutes dk önce';
  }

  @override
  String prayerInDuration(String duration) {
    return '$duration kaldı';
  }

  @override
  String get notifLockScreenVerseToggle => 'Kilit ekranında Günün Ayeti';

  @override
  String get notifLockScreenVerseSubtitle =>
      'Android kilit ekranı bildirimi ve widget olarak günlük ayeti gösterir';

  @override
  String get navLearn => 'Öğren';

  @override
  String get navProfile => 'Profil';

  @override
  String get navQuickActions => 'Hızlı İşlemler';

  @override
  String get onboardingTitle => 'Mîkat\'a Hoş Geldiniz';

  @override
  String get onboardingSubtitle =>
      'Namaz vakitleri, kıble ve Kur\'an için sade, internetsiz yol arkadaşınız.';

  @override
  String get onboardingLocationTitle => 'Konum Erişimi';

  @override
  String get onboardingLocationSubtitle =>
      'Doğru namaz vakitleri ve kıble açısı için';

  @override
  String get onboardingNotificationsTitle => 'Bildirimler';

  @override
  String get onboardingNotificationsSubtitle =>
      'Vakit ve günlük hatırlatmalar için';

  @override
  String get onboardingAllowButton => 'İzin Ver';

  @override
  String get onboardingEnableButton => 'Aç';

  @override
  String get onboardingEnabledChip => 'Etkin';

  @override
  String get onboardingManualCityDivider => 'Veya şehri elle seçin';

  @override
  String get onboardingCitySearchHint => 'Şehir ara (ör. İstanbul, Londra)';

  @override
  String get onboardingContinueAction => 'Devam Et';

  @override
  String get onboardingSkipAction => 'Şimdilik atla';

  @override
  String get mosquesTitle => 'Yakındaki Camiler';

  @override
  String get mosquesSubtitle =>
      'Cihazınızın harita uygulamasıyla bulunduğunuz konuma yakın camileri bulun.';

  @override
  String get mosquesPresetMosque => 'Cami';

  @override
  String get mosquesPresetMasjid => 'Mescid';

  @override
  String get mosquesPresetFriday => 'Cuma Camisi';

  @override
  String get mosquesOpenMapsButton => 'Haritada Ara';

  @override
  String get mosquesNoLocationTitle => 'Henüz konum seçilmedi';

  @override
  String get mosquesNoLocationSubtitle =>
      'Yakındaki camileri aramak için önce konum seçebilir veya genel harita aramasını açabilirsiniz.';

  @override
  String mosquesCoordinatesLabel(String city, String lat, String lng) {
    return 'Konum: $city ($lat, $lng)';
  }

  @override
  String get mosquesLaunchError => 'Harita uygulaması açılamadı.';

  @override
  String get learnTitle => 'Öğren';

  @override
  String get learnSubtitle =>
      'Abdest ve namaz için adım adım internetsiz rehber';

  @override
  String get learnAllTab => 'Tümü';

  @override
  String get learnWuduTab => 'Abdest';

  @override
  String get learnPrayerTab => 'Namaz';

  @override
  String get learnEmptyTitle => 'Doğrulanmış rehber bekleniyor';

  @override
  String get learnEmptyBody =>
      'Abdest ve namaz rehberi metinleri Diyanet kaynağından doğrulandıktan sonra burada internetsiz olarak yer alacaktır.';

  @override
  String learnStepProgress(int current, int total) {
    return 'Adım $current / $total';
  }

  @override
  String learnPercentCompleted(int percent) {
    return '%$percent Tamamlandı';
  }

  @override
  String get learnPreviousStep => 'Önceki';

  @override
  String get learnNextStep => 'Sonraki';

  @override
  String get learnFinishStep => 'Tamamla';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileAccountFreeNote =>
      'Üyeliksiz yerel profil • Yalnızca cihazınızda saklanır';

  @override
  String get profileGuestName => 'Mîkat Yolcusu';

  @override
  String get profileEditNameTitle => 'Görünecek Ad';

  @override
  String get profileNameHint => 'Adınız (isteğe bağlı)';

  @override
  String get profileSaveNameAction => 'Kaydet';

  @override
  String get profileStatsTitle => 'İbadet Özeti';

  @override
  String get profileStatBookmarks => 'Yer İmi';

  @override
  String get profileStatLastRead => 'Son Okuma';

  @override
  String get profileStatDhikr => 'Zikir';

  @override
  String get profileNoReadingYet => 'Henüz okunmadı';

  @override
  String get profileSettingsSection => 'Ayarlar & Tercihler';

  @override
  String get profileOpenAllSettings => 'Tüm Ayarları Aç';

  @override
  String get profileReplayOnboarding => 'Başlangıç Kurulumunu Göster';

  @override
  String get sourcesLearnTitle => 'Abdest ve Namaz Rehberi';

  @override
  String get sourcesLearnBody =>
      'Abdest, teyemmüm ve örnek namaz kılınışı metinleri T.C. Diyanet İşleri Başkanlığı Namaz Portalı (namaz.diyanet.gov.tr) kaynağından alınmıştır.';

  @override
  String get sourcesTravelTitle => 'Yolculuk Duaları ve Seferilik';

  @override
  String get sourcesTravelBody =>
      'Yolculuk duaları Diyanet Hadislerle İslâm (C.7, s. 521) ve Kur\'an-ı Kerim (Zuhruf 43/13-14); seferilik hükümleri ve mezhep farkları Din İşleri Yüksek Kurulu (kurul.diyanet.gov.tr) fetvalarından alınmıştır.';
}
