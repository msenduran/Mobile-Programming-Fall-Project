# Öğrenci Evim: Proje Final Raporu

**İstanbul Üniversitesi-Cerrahpaşa · Mobile Programming · 2026-2027 Güz**

| | |
|---|---|
| **Proje adı** | Öğrenci Evim |
| **Proje ekibi** | Meriç Şenduran (proje yürütücüsü), Mehmet Kağan Kocadağ, Samet Genç |
| **GitHub (public)** | [https://github.com/msenduran/Mobile-Programming-Fall-Project](https://github.com/msenduran/Mobile-Programming-Fall-Project) |
| **Tanıtım videosu (YouTube, 1-3 dk)** | [https://www.youtube.com/watch?v=YM68JIAK8Vs](https://www.youtube.com/watch?v=YM68JIAK8Vs) |
| **Anlatım videosu (kod + kullanım, en fazla 20 dk)** | [Google Drive: anlatım videosu](https://drive.google.com/file/d/1DXEUY7awlOAL9VFxfcQniyYivM2SS4oR/view?usp=sharing) |
| **Teslim tarihi** | 26 Aralık 2026 |

## 1. Projenin amacı

Öğrenci Evim, aynı evde yaşayan öğrencilerin kira ve faturalarını birlikte takip ettiği, borç
durumunu herkesin görebildiği ve ev üyelerinin kendi aralarında konuşabildiği bir Android
uygulamasıdır.

**Problem.** Ortak evlerde kira, su, elektrik, doğalgaz ve internet ödemeleri genellikle mesajlarla
ya da akılda tutularak takip edilir. Kimin neyi ödediği belirsizleşir, son ödeme tarihleri kaçar ve
"ben ödemiştim" tartışmaları çıkar.

**Çözüm.** Bir üye evi oluşturur, diğerleri davet koduyla katılır. Faturalar tutarı, son ödeme
tarihi, ödeyeni ve kişi başı paylarıyla kaydedilir. Uygulama kimin kime ne kadar borçlu olduğunu
kendisi hesaplar ve son ödeme gününden önce hatırlatır.

**Hedef kitle.** 2-6 kişilik öğrenci evleri.

**İlham alınan uygulamalar.** Flatastic, Splitwise, Tody ve Fairshare incelendi. Öğrenci Evim fatura
bölüşümü, ev düzeni ve sohbeti öğrenci evine özel tek bir uygulamada toplar.

## 2. Proje ekibi ve organizasyon şeması

```
                     Meriç Şenduran
              Proje yürütücüsü, geliştirici
     Planlama · Mimari · Veri katmanı · Firebase · İnceleme
                            |
            +---------------+---------------+
            |                               |
  Mehmet Kağan Kocadağ                 Samet Genç
  Geliştirici,                         Geliştirici,
  halkla ilişkiler                     test ve raporlama
```

| Üye | GitHub | Projede yaptığı işler |
|---|---|---|
| Meriç Şenduran | `msenduran` | Mimari, veri modeli, SQLite ve Firebase katmanı, ev ve fatura ekranları, borç hesabı, bildirim, haftalık raporlar |
| Mehmet Kağan Kocadağ | `MehmetKaganKocadag` | Para ve tarih biçimlendirme, ev sohbeti, grafikli aylık harcama özeti, yalnızca kendi payını ödeme |
| Samet Genç | `samet760` | Ayarların cihazda saklanması, tema ve dil seçimi, ortak alışveriş listesi, ev işi nöbeti |

### Katkı oranları

`main` dalındaki Dart satırlarının `git blame` dağılımı (24 Aralık 2026, otomatik üretilen dil
dosyaları hariç). Her üye %5 şartının üzerindedir.

| Üye | Uygulama kodu (`lib/`) | Uygulama + test | Merge edilen PR |
|---|---|---|---|
| Meriç Şenduran | 4952 satır (%70,4) | 7860 satır (%69,3) | 24 |
| Mehmet Kağan Kocadağ | 1132 satır (%16,1) | 2154 satır (%19,0) | 4 |
| Samet Genç | 946 satır (%13,5) | 1323 satır (%11,7) | 4 |
| **Toplam** | **7030** | **11337** | **32** |

## 3. Gereksinimler

### 3.1 Fonksiyonel gereksinimler

| No | Gereksinim | Durum |
|---|---|---|
| F1 | Kullanıcı e-posta ve şifreyle kayıt olur, giriş ve çıkış yapar | Tamamlandı |
| F2 | Kullanıcı ev oluşturur veya 6 haneli davet koduyla bir eve katılır | Tamamlandı |
| F3 | Üye; türü, tutarı, son ödeme tarihi ve paylaşanlarıyla kira veya fatura ekler | Tamamlandı |
| F4 | Fatura eşit ya da kişiye özel tutarlarla bölünür | Tamamlandı |
| F5 | Ödenmemiş fatura düzenlenir, faturalar silinir | Tamamlandı |
| F6 | Üye faturanın tamamını veya yalnızca kendi payını ödendi olarak işaretler | Tamamlandı |
| F7 | Aylık fatura, son ödeme günü geçince sonraki ay için kendiliğinden eklenir | Tamamlandı |
| F8 | Uygulama kimin kime ne kadar borçlu olduğunu hesaplar ve gösterir | Tamamlandı |
| F9 | Son ödeme tarihinden bir gün önce saat 10:00 için yerel bildirim kurulur | Tamamlandı |
| F10 | Ev üyeleri ortak sohbette mesajlaşır | Tamamlandı |
| F11 | Aylık harcama toplamı ve kategori dağılımı grafikle gösterilir | Tamamlandı |
| F12 | Ortak alışveriş listesine ürün eklenir, alındı işaretlenir, silinir | Tamamlandı |
| F13 | Ev işleri haftalık nöbet sırasıyla üyelere dağıtılır | Tamamlandı |
| F14 | Üye, açık borcu, alacağı veya ödenmemiş payı yoksa evden ayrılır | Tamamlandı |
| F15 | Tema (sistem, açık, koyu) ve dil (Türkçe, İngilizce) seçilir | Tamamlandı |
| F16 | Yeni sohbet mesajı için bildirim gelir (#41) | Yapılmadı, gelecek iş |
| F17 | Ev veya oda ilanı verilir ve aranır | Kapsam dışı, uzak gelecek |

### 3.2 Fonksiyonel olmayan gereksinimler

| No | Gereksinim | Nasıl karşılandı |
|---|---|---|
| N1 | **Çevrimdışı kullanım:** ev ve faturalar internetsiz görüntülenir | SQLite'ta kopya tutulur; yazmalar Firestore kuyruğunda bekler, bağlantı gelince gönderilir. Eve katılmak için internet gerekir. |
| N2 | **Senkronizasyon:** değişiklikler diğer telefonlara kendiliğinden ulaşır | Firestore dinleyicileri ve `HouseSyncService` |
| N3 | **Güvenlik ve gizlilik:** evin verisini yalnızca üyeleri okur | Firebase Auth ve Firestore güvenlik kuralları |
| N4 | **Doğruluk:** para hesabında yuvarlama hatası olmaz | Tutarlar kuruş cinsinden tam sayı; payların toplamı faturaya eşit olmak zorunda |
| N5 | **Sürdürülebilirlik:** depolama değişince ekranlar yeniden yazılmaz | MVVM ve soyut repository sınıfları |
| N6 | **Test edilebilirlik** | 229 Flutter testi (birim, veritabanı, widget) ve 20 Firestore kural testi |
| N7 | **Yerelleştirme:** arayüz metinleri iki dilde sunulur | `flutter_localizations` ve `intl`, TR/EN `.arb` dosyaları |
| N8 | **Güncellenebilirlik:** eski sürümdeki yerel veri korunur | Sürümlü SQLite şeması (v4) ve migration adımları |
| N9 | **Platform** | Flutter, hedef platform Android |

## 4. Teknik yapı

Kod, Flutter'ın resmi Compass örneğinin sadeleştirilmiş MVVM düzenini izler. Katmanlar yukarıdan
aşağıya konuşur:

```
Ekran (widget)              arayüzü çizer, kullanıcı eylemini iletir
   |
ViewModel (ChangeNotifier)  ekranın durumunu tutar
   |
Repository (soyut sınıf)    verinin tek kapısı
   |
Repository uygulaması       _firebase, _sqlite
   |
Servis                      SQLite, Firestore senkronizasyonu, bildirim, ayarlar
```

| Alan | Seçim |
|---|---|
| Durum yönetimi | `provider` + `ChangeNotifier` |
| Navigasyon | Flutter `Navigator` |
| Yerel depolama | `sqflite` (SQLite), küçük ayarlar için `shared_preferences` |
| Uzak sunucu | Firebase Auth, Cloud Firestore |
| Bildirim | `flutter_local_notifications` + `timezone` |
| Grafik | `fl_chart` |

**Depolama.** Zorunlu depolama gereksinimi hem SQLite hem uzak sunucuyla karşılanır. Ev, üye, fatura
ve paylar Firestore'dadır ve SQLite'ta `houses`, `members`, `bills`, `bill_shares` tablolarına
kopyalanır. Sohbet, alışveriş listesi ve ev işleri yalnızca Firestore'dadır; bunların çevrimdışı
kopyasını Firestore'un kendi önbelleği tutar.

Ayrıntılı mimari doküman: [`docs/architecture.md`](https://github.com/msenduran/Mobile-Programming-Fall-Project/blob/main/docs/architecture.md)

### Ekran görüntüleri

| Karşılama | Fatura listesi | Borçlar |
|---|---|---|
| ![Karşılama](screenshots/12-welcome.png) | ![Fatura listesi](screenshots/12-bill-list.png) | ![Borçlar](screenshots/12-balances.png) |

| Farklı tutarlarla bölme | Fatura payları | Hatırlatma bildirimi |
|---|---|---|
| ![Farklı tutarlar](screenshots/12-custom-split.png) | ![Paylar](screenshots/12-bill-shares.png) | ![Bildirim](screenshots/17-bill-reminder.png) |

| Ev sohbeti | Aylık harcama | Koyu tema |
|---|---|---|
| ![Sohbet](screenshots/15-chat.png) | ![Aylık harcama](screenshots/15-spending.png) | ![Koyu tema](screenshots/15-dark-theme.png) |

| Alışveriş listesi | Ev işleri |
|---|---|
| ![Alışveriş listesi](screenshots/15-shopping.png) | ![Ev işleri](screenshots/15-chores.png) |

## 5. İş planı ve görev tanımları

| Aşama | Hedef | Depolama |
|---|---|---|
| 1. Prototip | Ev, üyeler, faturalar ve borç özeti tek cihazda | SQLite |
| 2. Senkronizasyon | Telefonlar arası senkronizasyon ve ev sohbeti | SQLite + Firebase |
| 3. Final öncesi | Alışveriş listesi, nöbet, tema/dil, test | SQLite + Firebase |

| Üye | Başlangıç planındaki görev tanımı |
|---|---|
| Meriç Şenduran | Proje planı ve iş dağılımı, mimari, veri modeli ve repository katmanı, Firebase entegrasyonu, PR incelemeleri |
| Mehmet Kağan Kocadağ | Fatura modülü, yerel bildirimler, alışveriş listesi, tanıtım faaliyetleri |
| Samet Genç | Ev ve üyelik modülü, borç özeti ekranı, sohbet arayüzü, nöbet çizelgesi, test ve raporlama |

**Plandan sapmalar.** Prototip ekranları vize haftasına yetişmedi. Gecikmeyi kapatmak için ev,
fatura ve borç ekranları, bildirim ve Firebase geçişi Meriç Şenduran tarafından yapıldı. Buna
karşılık sohbet ve harcama özeti Mehmet Kağan Kocadağ'a, alışveriş listesi, nöbet ve tema/dil Samet
Genç'e verildi.

İlk plan: [`docs/scope-and-work-plan.pdf`](https://github.com/msenduran/Mobile-Programming-Fall-Project/blob/main/docs/scope-and-work-plan.pdf)

## 6. İş takip çizelgesi

İşler GitHub issue ve pull request'leri üzerinden takip edildi.

| Hafta | Tarih (2026) | Yapılan iş | Sorumlu | PR |
|---|---|---|---|---|
| 5 | 12-18 Ekim | Repo, katkı kuralları, PR şablonu | Meriç | #1, #2 |
| 6 | 19-25 Ekim | Konunun kesinleşmesi, mimari, uygulama iskeleti, veri modeli | Meriç | #4-#6 |
| 7 | 26 Ekim-1 Kasım | Kapsam, iş planı ve organizasyon dokümanı (1. teslim) | Meriç | #19 |
| 8 | 2-8 Kasım | Repoya kod girmedi | - | - |
| 9 | 9-15 Kasım | Vize haftası, repoya kod girmedi | - | - |
| 10 | 16-22 Kasım | 1. sunum (19 Kasım) | Ekip | - |
| 10 | 16-22 Kasım | Ev ve fatura repository'leri, borç hesabı, hatırlatma | Meriç | #20-#23 |
| 11 | 23-29 Kasım | Ayar servisi ile para/tarih biçimlendirme inceleme bekledi | Samet, Mehmet Kağan | #24, #25 |
| 12 | 30 Kasım-6 Aralık | #24 ve #25'in birleştirilmesi | Samet, Mehmet Kağan | #24, #25 |
| 12 | 30 Kasım-6 Aralık | Ev, fatura ve borç ekranları; Firebase geçişi | Meriç | #26-#28, #30 |
| 12 | 30 Kasım-6 Aralık | Sohbet, harcama özeti, kendi payını ödeme | Mehmet Kağan | #42, #43, #45 |
| 12 | 30 Kasım-6 Aralık | Fatura düzenleme, farklı tutarlar, aylık fatura, evden ayrılma | Meriç | #40, #46-#49 |
| 13 | 7-13 Aralık | Tema/dil, alışveriş listesi, ev işi nöbeti | Samet | #55-#57 |
| 13 | 7-13 Aralık | Çevrimdışı yazma, nöbet ve ayarlar düzeltmeleri | Meriç | #60 |
| 13 | 9 Aralık | 2. sunum | Ekip | - |
| 14 | 16 Aralık | Final sunumu | Ekip | - |
| 15 | 21-27 Aralık | Sürüm hazırlığı: uygulama adı, ikon, release APK, dokümanlar | Meriç | #61, #62 |
| Final | 24-26 Aralık | Tanıtım ve anlatım videoları, final raporu | Ekip | - |

## 7. Risk analizi ve B planı

| Risk | Olasılık | Etki | Önlem | B planı | Sonuç |
|---|---|---|---|---|---|
| Firebase geçişinin uzaması | Orta | Yüksek | Soyut repository katmanı, UUID kimlikler | Yalnızca SQLite kullanan tek cihazlık sürümü sunmak | Gerçekleşmedi, geçiş tamamlandı |
| Takvimin gerisinde kalmak | Yüksek | Yüksek | Önce çekirdek özellikler, haftalık takip | İşleri yeniden dağıtmak, ek özellikleri çıkarmak | Gerçekleşti; işler yeniden dağıtıldı, ekler de yetişti |
| Bir üyenin katkısının %5'in altında kalması | Yüksek | Yüksek | Katkı oranını raporlarda ölçmek | Kalan özellikleri o üyeye ayırmak | 5 Aralık'ta bir üye %1,0'daydı; şu an herkes %11'in üzerinde |
| PR incelemesinin gecikmesi | Orta | Orta | Küçük PR'lar, 2 günlük inceleme hedefi | İncelemeyi yürütücünün üstlenmesi | 11. haftada gerçekleşti, 12. haftada kapatıldı |
| Ev verisine yetkisiz erişim | Düşük | Yüksek | Firestore güvenlik kuralları ve kural testleri | Kuralları sıkılaştırıp yeniden yayınlamak | Bilinen bir olay yok |
| İnternet veya sunucu kesintisi | Orta | Orta | SQLite kopyası ve Firestore yazma kuyruğu | Veriyi yerelden göstermek, bağlantı gelince eşitlemek | Çevrimdışı ekleme emülatörde denendi |
| Sunumda canlı demonun çalışmaması | Orta | Yüksek | Demo hesabı ve verisini önceden hazırlamak | Ekran görüntüleri ve kayıtlı videoyla anlatmak | Ekran görüntüleri ve anlatım videosu hazırlandı |

## 8. İlerleme ve paylaşımlar

- **Haftalık raporlar (5-14. hafta):** [`docs/weekly/`](https://github.com/msenduran/Mobile-Programming-Fall-Project/tree/main/docs/weekly)
- **1. sunum (19 Kasım 2026):** [`docs/presentations/2026-11-19-sunum-1.pdf`](https://github.com/msenduran/Mobile-Programming-Fall-Project/blob/main/docs/presentations/2026-11-19-sunum-1.pdf)
- **2. sunum:** 9 Aralık 2026
- **Final sunumu:** 16 Aralık 2026
- **Tanıtım videosu (YouTube):** [https://www.youtube.com/watch?v=YM68JIAK8Vs](https://www.youtube.com/watch?v=YM68JIAK8Vs)
- **Uygulama anlatım videosu:** [https://drive.google.com/file/d/1DXEUY7awlOAL9VFxfcQniyYivM2SS4oR/view?usp=sharing](https://drive.google.com/file/d/1DXEUY7awlOAL9VFxfcQniyYivM2SS4oR/view?usp=sharing)
- **Tanıtım videosunun Google Drive kopyası:** [https://drive.google.com/file/d/1VzhX2evNPddJtaCacbg4104BmhBHZj7N/view?usp=sharing](https://drive.google.com/file/d/1VzhX2evNPddJtaCacbg4104BmhBHZj7N/view?usp=sharing)

## 9. Sonuç ve gelecek işler

Planlanan çekirdek özelliklerin tamamı ile iki ek özellik (alışveriş listesi ve ev işi nöbeti)
tamamlandı. Uygulama tek cihazda çalışan bir SQLite prototipinden, telefonlar arasında
senkronize olan ve internetsiz de kullanılabilen bir yapıya taşındı.

Sonraki adımlar: yeni mesaj bildirimi (#41), arayüz tasarımının iyileştirilmesi (#50-#53), Google
Play yayını ve uzun vadede ev/oda ilanı bölümü.
