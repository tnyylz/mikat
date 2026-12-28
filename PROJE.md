# Mîkat: Proje Şartnamesi (v1.2)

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

### 2.15 Yakındaki camiler
Seçili konum (veya GPS) koordinatıyla cihazın harita uygulamasını (`url_launcher` ile harita URI'si) açarak yakındaki camileri aratır. Uygulama içi harita SDK'sı, API anahtarı veya ücretli harita servisi kullanılmaz.

### 2.16 Öğren (Abdest ve namaz rehberi)
İnternetsiz, adım adım abdest ve vakit namazları rehberi sunar. Dinî içerik ve hükümler resmî/doğrulanmış Diyanet kaynağından alınır; doğrulanmadan uydurulmaz.

### 2.17 Yerel profil
Üyelik, giriş ve sunucu olmadan yalnızca cihazda (`shared_preferences`) saklanan yerel profil. İsteğe bağlı ad/hitap, okuma ve zikir özeti, çoklu yer imleri ve Ayarlar'a hızlı erişim içerir.

### Kapsam dışı (v2+)
Yol planı, sessize alma hatırlatması, Esmaül Hüsna.
Tefsir, sesli okuma (sesli tilavet), ezan sesi, kaza takibi, reklamsız ücretli sürüm, ek diller, iOS.

## 3. Ekranlar ve akış
İlk açılış: Karşılama → Konum → Bildirim → Ana Sayfa (her adım atlanabilir).

Alt menü: **Ana Sayfa · Kur'an · + (Hızlı İşlemler) · Öğren · Profil**

| Ekran | Yukarıdan aşağıya |
|---|---|
| Ana Sayfa | Şehir/karşılama başlığı · halka geri sayım ve 3 noktalı zaman çizelgesi (dokununca Günlük Vakitler açılır) · günün ayeti · hızlı erişim · banner |
| Günlük Vakitler | Şehir, tarih ve hesaplama çipi · sonraki aktif vakit ilerleme kartı · 6 vakit ve şampanya renkli kerahat aralıkları (vakit bazlı bildirim düğmeli) |
| Kur'an | Devam et kartı · çoklu yer imleri · sure listesi → okuma ekranı (sure bazlı kaldığı ayetten devam) |
| `+` (Hızlı İşlemler) | Zikirmatik, Kıble, Yakındaki camiler, Aylık çizelge, Dini günler ve Yolculuk için tek dokunuşluk menü |
| Öğren | Abdest rehberi · Namaz rehberi (adım adım, internetsiz) |
| Profil | Üyeliksiz yerel profil özeti · yer imleri/okuma/zikir istatistikleri · Ayarlar (gruplanmış liste) |
| Kıble & Araçlar | Alt menü sekmesi değil; Ana Sayfa hızlı erişiminden ve `+` menüsünden açılır |

Her ekranda yükleniyor, hata, boş ve izin yok durumları tasarlanır.

## 4. Tasarım sistemi
Stitch "Noor Sanctuary" tasarım sistemi esas alınır (sade + cam görünümü, tek zümrüt vurgu).

| Rol | Açık | Koyu |
|---|---|---|
| Zemin | #FCFDFC | #101810 |
| Kart | #FFFFFF | #1A241A |
| Ana renk (yazı, ikon, düğme) | #006E01 | #13EC13 |
| Zümrüt vurgu (yalnızca dolgu: halka, aktif nokta, `+` düğmesi, rozet) | #13EC13 | #13EC13 |
| Metin | #0F172A | #E8F5DF |
| İkincil metin | #64748B | #B5CCC1 |
| Kerahat (şampanya) | #F3E5AB tonları | #F3E5AB tonları |

- `#13EC13` ve `#0FA80F` açık zeminde yazı için kullanılmaz; yeşil yazı `#006E01`. Metin kontrastı en az 4.5:1.
- Yazı: Arayüz için Inter, Arapça için Amiri Quran, meal/ayet vurgusu için Playfair Display İtalik (hepsi uygulamaya gömülü, OFL lisanslı).
- Aralıklar 4/8/12/16/24/32; kart köşesi 16 (büyük kart 24); çip, düğme ve alt menü hap şeklinde; dokunma alanı en az 48 dp.
- Yumuşak gölge (`0 4 20 -2 / %5`), ince kenarlık (`#F1F5F9`), cam görünümlü alt menü.
- Marka adı her yerde **Mîkat**; Stitch'teki "Noor Sanctuary", avatar fotoğrafı ve örnek metinler kullanılmaz.
- Saat: Türkçede 24 saat, İngilizcede AM/PM.
- Sade, az animasyon; sağdan sola Arapça doğru hizalanır.

## 5. Mimari
- Özellik bazlı klasörleme; katmanlar: `data` → `domain` → `presentation`.
- Durum: `flutter_riverpod`. Yönlendirme: `go_router`. Saklama: `shared_preferences`.
- Diğer paketler: `geolocator`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `home_widget`, `share_plus`, `google_mobile_ads`, `hijri`, `intl`, `url_launcher`. Pusula için bakımı süren bir paket seçilir. Her paket eklenmeden önce güncelliği ve lisansı kontrol edilir.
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
│   ├── features/  (onboarding, home, prayer_times, qibla, quran, dhikr, calendar, travel, learn, profile, settings)
│   └── l10n/      (app_tr.arb, app_en.arb)
└── test/          (lib ile aynı yapı)
```

## 6. Reklam ve gizlilik
- Yalnızca Ana Sayfa ve Araçlar'da altta banner. Kur'an, kıble, zikirmatik, dualar, Öğren, Profil ve bildirimde reklam yok; tam ekran reklam yok.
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
| 9 Yeni Gezinme & Özellikler | Yeni alt menü (`Ana Sayfa · Kur'an · + · Öğren · Profil`), Ana Sayfa hızlı erişim (`Kıble`, `Araçlar`), Yakındaki camiler (harita), Öğren (abdest ve namaz rehberi), Yerel Profil | Tüm sekmeler ve `+` çalışır; Kıble/Araçlar Ana Sayfa'dan açılır; harita açılır; Öğren ve Profil internetsiz çalışır; testler geçer |

İmzalama anahtarı depoya konmaz, güvenli bir yerde yedeklenir. Play'in güncel hedef API seviyesi yayın öncesi kontrol edilir. Test kullanıcıları Faz 5'te bulunmaya başlanır.

### Yayın öncesi kontrol listesi
- Kerahat süreleri Diyanet Din İşleri Yüksek Kurulu esas alınarak güncellendi (`45 / 10 / 45 dk`); il bazlı doğrulamalar yayın öncesi kontrol edilir.
- Öğren (abdest, teyemmüm ve örnek namaz rehberi) metinleri T.C. Diyanet İşleri Başkanlığı (`namaz.diyanet.gov.tr`) kaynağından doğrulanarak eklendi; diğer vakit namazı özetleri ve yolculuk duaları yayın öncesi genişletilebilir.

## 9. Proje yönetimi ve Git
- GitHub Projects sütunları: Backlog → Yapılacak → Yapılıyor → Test → Bitti. Her faz bir Milestone, her iş bir Issue.
- Aynı anda en fazla 2 iş "Yapılıyor"da.
- `main` her zaman çalışır. Dal adı `feature/12-qibla-screen`. PR açıklamasında `Closes #12`.
- Commit: `feat:`, `fix:`, `test:`, `docs:`, `chore:`.
- "Bitti" tanımı: çalışıyor, telefonda denendi, testler geçti, iki dil metni var.
