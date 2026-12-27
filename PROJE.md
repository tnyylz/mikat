# Mîkat: Proje Şartnamesi (v1.1)

Bu belge projenin tek doğru kaynağıdır. Kararlar burada yazar; değişiklik gerekirse önce belge güncellenir.

## 1. Özet
- **Problem:** Sık seyahat eden Müslümanlar bulundukları yerde vakitleri ve kıbleyi hızlıca, internetsiz görmek istiyor.
- **Platform:** Önce Android, sonra (ayrı sürümde) iOS. **Teknoloji:** Flutter (güncel kararlı sürüm).
- **Diller:** Türkçe ve İngilizce. Cihaz dili Türkçe değilse İngilizce.
- **Gelir:** AdMob banner.
- **Sınırlar:** Sunucu, veritabanı, üyelik, Docker ve ücretli API yok.
- **Ad:** "Mîkat" (belirlenmiş vakit ve yer; yayından önce mağaza ve marka kontrolü yapılacak). Paket kimliği: `com.tunay.mikat` (yayından sonra değiştirilemez).
- **Geliştirici:** tek kişi, öğrenerek ilerliyor.

## 2. MVP özellikleri ve kuralları

### 2.1 Konum
- İlk açılışta neden istendiği açıklanır, sonra yaklaşık konum izni istenir.
- İzin yoksa şehir elle aranır. Şehir listesi uygulamayla gelir (`cities.json`: ad, ülke, enlem, boylam, IANA saat dilimi; kaynak GeoNames, atıf gerekir).
- Şehir adı, listedeki en yakın şehirden bulunur (internetsiz).
- Uygulama açıldığında konum yenilenir. 25 km'den fazla değişim veya saat dilimi değişimi varsa vakitler ve bildirimler yeniden hesaplanır. Arka planda konum takibi yok.

### 2.2 Namaz vakitleri
- İmsak, Güneş, Öğle, İkindi, Akşam, Yatsı. Sonraki vakte canlı geri sayım. Güneş için bildirim varsayılan kapalı.
- `adhan_dart` (^2.0.1) ile cihazda hesap. Türkiye'de `turkiye()` yöntemi (Diyanet'e **yaklaşık**); yurt dışında varsayılan Muslim World League, Kuzey Amerika'da ISNA.
- Ayarlardan yöntem, ikindi hesabı (standart / Hanefi) ve vakit başına ±30 dk düzeltme.
- Saatler seçili şehrin saat diliminde gösterilir.
- Yüksek enlem kuralı uygulanır.

### 2.3 Bildirimler
- Vakit bazında aç/kapat; "vaktinde" veya 15/30 dk önce.
- Sistem sesi (ezan sesi v2'de, lisanslı kayıtla).
- En az 7 gün ileriye planlanır; uygulama açılışında, ayar değişiminde ve telefon yeniden başlayınca yenilenir.
- Android bildirim ve tam zamanlı alarm izinleri istenir; reddedilirse kullanıcıya etkisi anlatılır.

### 2.4 Kıble
- Kâbe: 21.4225, 39.8262. Açı büyük daire yöntemiyle hesaplanır.
- Pusula manyetik kuzeyi verir; **manyetik sapma düzeltilerek** gerçek kuzey kullanılır.
- Doğruluk düşükse "telefonu 8 çizerek kalibre et" uyarısı. Sensör yoksa yalnızca derece gösterilir.

### 2.5 Kur'an ve günün ayeti
- Arapça metin: Tanzil (atıf yapılır, metin **hiç değiştirilmez**).
- Anlam: İngilizce Pickthall (1930); Türkçe Elmalılı Hamdi Yazır'ın **özgün** meali (sadeleştirilmiş baskılar telifli olabilir). Dosyanın kaynağı ve kullanım hakkı yayından önce doğrulanır. Özgün dil ağırdır; izinli güncel meal bulunursa değiştirilir.
- Sure listesi, okuma ekranı, yazı boyutu, anlamı aç/kapat, son okunan yer, yer imi.
- Günün ayeti: elle seçilip doğrulanmış en az 100 kısa ayet; tarihe göre sırayla döner. "Sureyi oku" düğmesi.

### 2.6 Zikirmatik
Büyük dokunma alanı, hedef 33 / 99 / serbest, titreşim (kapatılabilir), sıfırlamada onay, sayaç saklanır.

### 2.7 Takvim
Aylık vakit çizelgesi (ileri/geri ay), hicri tarih (±2 gün düzeltme ayarı), dini günler (`holy_days.json`, Diyanet takviminden elle girilir, yıllık güncellenir).

### 2.8 Yolculuk
Yolculuk duaları (Arapça, okunuş, anlam) ve seferilik bilgisi; mezhep farkları belirtilir, her metnin kaynağı gösterilir.

### 2.9 Ana ekran widget'ı
Şehir, sonraki vakit, saati. `home_widget` + Android yerel kodu (Kotlin). Saniyelik sayaç için Android `Chronometer` kullanılır.

### 2.10 Ayarlar
Dil, tema (sistem/açık/koyu), konum, hesaplama, bildirimler, hicri düzeltme, gizlilik, reklam izni, kaynaklar ve lisanslar, iletişim.

### 2.11 Ramazan modu
Hicri takvime göre (düzeltme ayarıyla) kendiliğinden açılır, ayardan elle de açılır. Ana Sayfa'da iftara (Akşam) ve sahurun bitişine (İmsak) sayaç; iftar ve sahur hatırlatması.

### 2.12 Cuma hatırlatması
Cuma günü, kullanıcının seçtiği sürede (varsayılan: Öğle'den 60 dk önce) bildirim; dokununca Kehf suresi açılır. Kapatılabilir.

### 2.13 Kerahat vakitleri
Güneş doğuşu sonrası, öğle öncesi ve gün batımı öncesi aralıklar vakit listesinde gösterilir. Süreler Diyanet kaynağından doğrulanıp tek bir ayar dosyasında tutulur; doğrulanmadan yayınlanmaz.

### 2.14 Ayet paylaşımı
Günün ayetinden cihazda görsel kart üretilir (Arapça, anlam, sure ve ayet numarası, meal kaynağı, küçük Mîkat imzası) ve `share_plus` ile paylaşılır. Kartta reklam yok.

### Kapsam dışı (v2+)
Yol planı, sessize alma hatırlatması, Esmaül Hüsna.


Sesli tilavet, ezan sesi, kaza takibi, cami bulucu, reklamsız ücretli sürüm, ek diller, iOS.

## 3. Ekranlar ve akış
İlk açılış: Karşılama → Konum → Bildirim → Ana Sayfa (her adım atlanabilir).

Alt menü: **Ana Sayfa · Kıble · Kur'an · Araçlar · Ayarlar**

| Ekran | Yukarıdan aşağıya |
|---|---|
| Ana Sayfa | Şehir ve tarih (miladi, hicri) · geri sayım kartı · 6 vakit (sıradaki çerçeveli) · günün ayeti · banner |
| Kıble | Pusula · açı · doğruluk uyarısı |
| Kur'an | Devam et kartı · sure listesi → okuma ekranı |
| Araçlar | Zikirmatik · Aylık çizelge · Dini günler · Yolculuk |
| Ayarlar | Gruplanmış liste |

Her ekranda yükleniyor, hata, boş ve izin yok durumları tasarlanır.

## 4. Tasarım sistemi
| Rol | Açık | Koyu |
|---|---|---|
| Zemin | #F6F4EE | #101815 |
| Kart | #FFFFFF | #1A2622 |
| Ana renk | #1F5C4D | #2F7A66 |
| Vurgu (süs, çerçeve) | #C9A25E | #D4B374 |
| Metin | #1E2A26 | #ECEFEA |

- Altın rengi açık zeminde yazı için kullanılmaz. Metin kontrastı en az 4.5:1.
- Yazı: Arayüz için Inter, Arapça için Amiri Quran (ikisi de uygulamaya gömülü).
- Aralıklar 4/8/16/24; köşe yarıçapı 12; dokunma alanı en az 48 dp.
- Sade, az animasyon; sağdan sola Arapça doğru hizalanır.

## 5. Mimari
- Özellik bazlı klasörleme; katmanlar: `data` → `domain` → `presentation`.
- Durum: `flutter_riverpod`. Yönlendirme: `go_router`. Saklama: `shared_preferences`.
- Diğer paketler: `geolocator`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `home_widget`, `share_plus`, `google_mobile_ads`, `hijri`, `intl`. Pusula için bakımı süren bir paket seçilir. Her paket eklenmeden önce güncelliği ve lisansı kontrol edilir.
- Vakit ve kıble hesabı saf Dart'tır; arayüzden bağımsız test edilir.

```
mikat/
├── AGENTS.md
├── PROJE.md
├── README.md
├── .github/workflows/ci.yml
├── android/
├── assets/
│   ├── data/      (cities, quran_ar, quran_tr, quran_en, daily_ayahs, duas, holy_days .json)
│   ├── fonts/
│   └── icons/
├── lib/
│   ├── main.dart
│   ├── app/       (router, theme)
│   ├── core/      (services: location, notification, storage, ads; utils; widgets)
│   ├── features/  (onboarding, home, prayer_times, qibla, quran, dhikr, calendar, travel, settings)
│   └── l10n/      (app_tr.arb, app_en.arb)
└── test/          (lib ile aynı yapı)
```

## 6. Reklam ve gizlilik
- Yalnızca Ana Sayfa ve Araçlar'da altta banner. Kur'an, kıble, zikirmatik, dualar ve bildirimde reklam yok; tam ekran reklam yok.
- Geliştirmede **yalnızca test reklam kimlikleri** (gerçek reklama kendi tıklaman hesabı kapattırabilir).
- Uygunsuz kategoriler (kumar, alkol, flört vb.) AdMob'da engellenir.
- Google UMP ile onay ekranı; KVKK/GDPR uyumlu gizlilik politikası (GitHub Pages'te ücretsiz), `app-ads.txt`.
- Play "Veri güvenliği" formu reklam SDK'sının topladıklarını da içerir.

## 7. Kalite
- Birim testleri: vakit hesabı, saat dilimi ve yaz saati, kıble açısı, günün ayeti, bildirim planlama.
- Vakitler 5 şehirde (İstanbul, Bursa, Mekke, Londra, Oslo) resmî kaynaklarla karşılaştırılır; farklar kaydedilir.
- Gerçek telefonda: uçak modu, saat dilimi değişimi, yeniden başlatma, pil tasarrufu, izin reddi.
- CI (GitHub Actions): `flutter analyze` ve `flutter test`.

## 8. Fazlar
Her faz bitince telefonda çalışan bir şey olmalı. Kabul koşulu sağlanmadan sonraki faza geçilmez.

| Faz | İşler | Kabul koşulu |
|---|---|---|
| 0 Hazırlık | Flutter SDK, Android Studio, depo, GitHub Projects, CI | Boş uygulama telefonda açılır, CI yeşil |
| 1 İskelet | Tema, 5 sekme, iki dil | Dil ve tema değişir |
| 2 Vakitler | Konum, şehir listesi, hesap, Ana Sayfa, kerahat | İnternetsiz doğru vakit, testler geçer |
| 3 Bildirim ve kıble | Planlama, izinler, Cuma hatırlatması, pusula | Uygulama kapalıyken bildirim gelir; kıble doğrulanır |
| 4 Kur'an | İçerik, okuma, günün ayeti, ayet paylaşımı | Metin kaynakla birebir aynı |
| 5 Araçlar | Zikirmatik, takvim, yolculuk, Ramazan modu | Her araç internetsiz çalışır |
| 6 Widget | Android widget | Vakit geçince güncellenir |
| 7 Reklam ve gizlilik | Banner, onay, politika | Test reklamı görünür, onay çalışır |
| 8 Yayın | İkon, ekran görüntüsü, imzalama, mağaza metni, kapalı test | En az 12 kişi, 14 gün kesintisiz; sonra üretim başvurusu |

İmzalama anahtarı depoya konmaz, güvenli bir yerde yedeklenir. Play'in güncel hedef API seviyesi yayın öncesi kontrol edilir. Test kullanıcıları Faz 5'te bulunmaya başlanır.

### Yayın öncesi kontrol listesi
- Kerahat süreleri Diyanet kaynağından doğrulanacak (doğrulanana kadar ayar dosyasında `null` ve arayüzde kapalı tutulur).

## 9. Proje yönetimi ve Git
- GitHub Projects sütunları: Backlog → Yapılacak → Yapılıyor → Test → Bitti. Her faz bir Milestone, her iş bir Issue.
- Aynı anda en fazla 2 iş "Yapılıyor"da.
- `main` her zaman çalışır. Dal adı `feature/12-qibla-screen`. PR açıklamasında `Closes #12`.
- Commit: `feat:`, `fix:`, `test:`, `docs:`, `chore:`.
- "Bitti" tanımı: çalışıyor, telefonda denendi, testler geçti, iki dil metni var.
