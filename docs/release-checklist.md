# Mîkat — Yayın Öncesi Kontrol Listesi (Pre-Release Checklist)

Bu listedeki tüm maddeler tamamlanmadan Google Play üretim (production) yayını yapılmaz.

## 1. Dini İçerik ve Hesaplama Doğrulamaları
- [x] **Kerahat süreleri doğrulandı:** Diyanet Din İşleri Yüksek Kurulu esas alınarak `KerahatConfig.current` içine 45 dk (güneş sonrası), 10 dk (öğle öncesi), 45 dk (akşam öncesi) olarak girildi.
- [x] **Kur'an ve Günün Ayeti verileri eklendi:**
  - `assets/data/quran_ar.json` (Tanzil `quran-uthmani.txt` — 114 sure / 6.236 ayet, metin değiştirilmeden, `https://tanzil.net` CC BY 3.0 atfıyla)
  - `assets/data/quran_tr.json` (Elmalılı Hamdi Yazır `tr.yazir.txt` — yayından önce ticari/reklamlı kullanım izni teyit edilecek)
  - `assets/data/quran_en.json` (Pickthall `en.pickthall.txt` — 1930 baskısı)
  - `assets/data/daily_ayahs.json` (Tanzil metinlerinden derlenmiş 110 doğrulanmış ayet)
- [x] **Dini günler (`assets/data/holy_days.json`):** 2026 ve 2027 yılları için `vakithesaplama.diyanet.gov.tr` verileri girildi.
- [ ] **5 Şehir Vakit Karşılaştırması:** İstanbul, Bursa, Mekke, Londra ve Oslo için hesaplanan vakitler resmî kaynaklarla karşılaştırılıp farklar kaydedilecek.

## 2. Reklam, Gizlilik ve Yasal Gereksinimler
- [ ] **AdMob gerçek kimlikleri:** `AndroidManifest.xml` (`APPLICATION_ID`) ve Dart (`AdConstants`) içindeki test kimlikleri yalnızca üretim derlemesi öncesi gerçek AdMob kimlikleriyle değiştirilecek (uygunsuz reklam kategorileri AdMob panelinden engellenecek).
- [ ] **GitHub Pages:** `docs/privacy-policy.md` ve `docs/app-ads.txt` (gerçek yayıncı ID'siyle) yayınlanacak ve Play Console'a gizlilik politikası URL'si eklenecek.
- [ ] **Play Veri Güvenliği Formu:** Konum (yaklaşık, cihaz içi) ve AdMob SDK veri toplama beyanı doldurulacak.
- [ ] **Marka & Ad Kontrolü:** "Mîkat" adının Google Play'de çakışma durumu kontrol edilecek.

## 3. Gerçek Cihaz Testleri
- [ ] Uçak modunda (internetsiz) vakitler, kıble, zikirmatik, takvim ve widget test edildi.
- [ ] Saat dilimi değişimi ve şehir değişiminde vakitlerin/bildirimlerin yenilenmesi test edildi.
- [ ] Telefon yeniden başlatıldığında bildirimlerin ve widget'ın çalışmaya devam ettiği doğrulandı.
- [ ] Pil tasarrufu açıkken ve bildirim/konum izinleri reddedildiğinde uygulamanın çökmediği doğrulandı.

## 4. İmzalama, Teknik Kontroller ve Kapalı Test
- [ ] **Release Keystore oluşturuldu ve güvenli yedeklendi** (depoya konmaz!):
  ```powershell
  keytool -genkey -v -keystore C:\Users\tunay\mikat-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mikat
  ```
  Ardından `android/key.properties` dosyası oluşturulacak (`storePassword`, `keyPassword`, `keyAlias=mikat`, `storeFile=...`).
- [ ] **Hedef API Seviyesi:** Google Play'in güncel zorunlu `targetSdkVersion` değeri kontrol edildi.
- [ ] **App Bundle derlendi:** `flutter build appbundle --release` hatasız tamamlandı.
- [ ] **Kapalı Test (Closed Testing):** En az **12 test kullanıcısı** ile **14 gün kesintisiz** kapalı test tamamlandı.
