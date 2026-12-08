# Hafta 12 İlerleme Raporu (30 Kasım – 6 Aralık 2026)

**Proje:** Öğrenci Evim
**Dönem:** Vize sonrası 3. hafta
**Hazırlayan:** Meriç Şenduran (proje yürütücüsü)

> 5 Aralık itibarıyla yazıldı (2 Aralık'taki ilk halinin güncellemesi).

## Özet

Projenin en yoğun haftası oldu. Vize prototipinin ekranları tamamlandı ve uygulama Firebase'e
taşındı: hesapla giriş, ev ve faturalar artık her üyenin kendi telefonunda senkron, SQLite çevrimdışı
önbellek olarak kalıyor. Ardından ek özellikler için issue'lar (#31–#39) açılıp ekibe dağıtıldı.
Mehmet Kağan ev sohbetini, aylık harcama özetini ve "sadece payımı öde" özelliğini; Meriç fatura
düzenlemeyi, eşit olmayan bölüşümü, aylık tekrarlayan faturaları ve evden ayrılmayı yazdı.
Hafta içinde 15 PR merge edildi.

## Tamamlanan işler

| Issue | PR | Kim | Ne yapıldı |
|---|---|---|---|
| #8 | [#24](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/24) | Samet Genç | `PreferencesService`: mevcut evi telefonda hatırlama |
| #12 | [#25](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/25) | Mehmet Kağan Kocadağ | Para ve tarih biçimlendirme |
| #9, #10 | [#26](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/26) | Meriç Şenduran | Karşılama, ev oluşturma ve katılma ekranları, ayarlar, davet kodu |
| #13, #14 | [#27](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/27) | Meriç Şenduran | Fatura listesi, fatura detayı, fatura ekleme formu |
| #16 | [#28](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/28) | Meriç Şenduran | Borçlar sekmesi |
| – | [#29](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/29) | Meriç Şenduran | 5–12. hafta raporları ve 1. sunum |
| – | [#30](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/30) | Meriç Şenduran | Firebase Auth + Firestore: giriş/kayıt, ev, üyeler ve faturalar Firestore'da; SQLite önbellek; Firestore güvenlik kuralları |
| #36 | [#40](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/40) | Meriç Şenduran | Ödenmemiş faturayı düzenleme |
| #31 | [#42](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/42) | Mehmet Kağan Kocadağ | Ev sohbeti (Firestore, gerçek zamanlı) |
| #32 | [#43](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/43) | Mehmet Kağan Kocadağ | Grafikli aylık harcama özeti |
| #44 | [#45](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/45) | Mehmet Kağan Kocadağ | Ödenmemiş bir faturada yalnızca kendi payını ödeme |
| #38 | [#46](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/46) | Meriç Şenduran | Faturayı eşit olmayan tutarlarla bölme |
| #37 | [#47](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/47) → [#49](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/49) | Meriç Şenduran | Her ay kendiliğinden eklenen aylık faturalar |
| #39 | [#48](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/48) → [#49](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/49) | Meriç Şenduran | Ayarlardan evden ayrılma |

### Öne çıkanlar

- **Firebase geçişi (#30):** Her değişiklik önce SQLite'a, sonra Firestore'a yazılıyor; başka
  telefondaki değişiklikler `HouseSyncService` ile SQLite'a geliyor. Uygulama internetsiz de
  açılıyor ve faturalar görünüyor. Tablolar baştan `house_id` ve UUID ile tasarlandığı için geçiş
  yeniden yazım değil, ekleme oldu.
- **Firestore güvenlik kuralları:** Bir evi yalnızca üyeleri görebiliyor; kullanıcı evin üye
  listesine yalnızca kendini ekleyip çıkarabiliyor. Kurallar artık bilgisayardaki Firestore
  emülatöründe 14 testle sınanıyor (`app/firestore_test/`, gerçek projeye bağlanmıyor).
- **Ev sohbeti ve harcama grafiği (Mehmet Kağan):** sohbet Firestore'dan anlık geliyor; aylık
  özet `fl_chart` ile kategori bazında gösteriliyor.
- **Eşit olmayan bölüşüm:** büyük odadaki daha fazla kira ödeyebiliyor. Tutarlar toplamı
  tutmadıkça form kaydetmiyor, kalan tutarı yazarken gösteriyor.
- **Aylık faturalar:** kira gibi faturalar son ödeme günü geçince gelecek ay için kendiliğinden
  ekleniyor. İki telefon aynı anda açsa bile fatura bir kez oluşuyor (kimlik eski faturadan ve
  aydan türetiliyor).
- **Evden ayrılma:** borcu, alacağı veya ödenmemiş payı olan üye ayrılamıyor; uygulama nedenini
  söylüyor. Ayrılan üyenin adı eski faturalarda kalıyor.
- **Emülatörde denendi** (`Medium_Phone_API_37.0`, Firebase ile, deneme evinde):

| Farklı tutarlarla bölme | Fatura detayı ve paylar | Evden ayrılma kontrolü |
|---|---|---|
| ![farklı tutarlar](../screenshots/12-custom-split.png) | ![paylar](../screenshots/12-bill-shares.png) | ![ayrılamazsın](../screenshots/12-cannot-leave.png) |

İlk ekran görüntüleri (2 Aralık, Firebase öncesi):

| Karşılama | Davet kodu | Ayarlar |
|---|---|---|
| ![karşılama](../screenshots/12-welcome.png) | ![davet kodu](../screenshots/12-invite-code.png) | ![ayarlar](../screenshots/12-settings.png) |

| Fatura listesi | Fatura detayı | Borçlar |
|---|---|---|
| ![liste](../screenshots/12-bill-list.png) | ![detay](../screenshots/12-bill-detail.png) | ![borçlar](../screenshots/12-balances.png) |

## Sayılarla

- 15 PR merge edildi (#24–#30, #40, #42, #43, #45–#49); 14 issue kapandı.
- Testler: 215 Flutter testi ve 14 Firestore kural testi, hepsi geçiyor. `flutter analyze` hata
  vermiyor. (Hafta başında 112 test vardı.)
- Veritabanı sürümü 1'den 4'e çıktı (üyenin hesabı, aylık fatura günü, evden ayrılma tarihi); her
  sürüm için migration testi var.

### Katkı oranları

`app/` altındaki satırların kime ait olduğu (`git blame`, otomatik üretilen dil dosyaları hariç),
5 Aralık:

| Üye | Satır | Pay | Geçen hafta |
|---|---|---|---|
| Meriç Şenduran | 8900 | %79,5 | %94,4 |
| Mehmet Kağan Kocadağ | 2184 | %19,5 | %4,0 |
| Samet Genç | 108 | %1,0 | %1,7 |

## Ekip üyelerinin durumu

| Üye | Bu hafta |
|---|---|
| Meriç Şenduran | Ekranlar (#26–#28), Firebase geçişi (#30), #36–#39, PR incelemeleri, haftalık raporlar |
| Mehmet Kağan Kocadağ | #25, sohbet (#42), aylık harcama özeti (#43), sadece payını ödeme (#45) |
| Samet Genç | #24 merge edildi (22 Kasım'da açılmıştı); kendisine verilen #33–#35 için henüz PR yok |

## Plana göre değişiklik

- Firebase geçişi plana göre Mehmet Kağan ve Samet'e verilecekti; vize prototipinin gecikmesini
  kapatmak için Meriç Şenduran tarafından yapıldı. Ek özellikler bunun yerine onlara verildi
  (#31–#35).
- #44 ("sadece payımı öde") planda yoktu; Mehmet Kağan ile konuşurken çıktı ve onun tarafından
  yapıldı.
- #47 ve #48 üst üste kurulu PR'lardı ve `main` yerine birbirlerinin dallarına merge edildi; kod
  #49 ile `main`'e alındı. Bundan sonra üst üste PR'larda alttaki merge edilince üsttekinin tabanı
  elle `main`'e çevrilecek.

## Riskler ve alınacak önlemler

- **Samet Genç'in katkı oranı (kritik):** %1,0 ile %5 şartının çok altında ve yeni kod geldikçe
  düşüyor. #33 (alışveriş listesi), #34 (nöbet) ve #35 (tema ve dil) kendisinde; üçünün toplamı
  %5'i rahatça geçirecek büyüklükte. Önlem: bu hafta en az birine başlaması ve PR açması, gerekirse
  ekipçe birlikte çalışılması.
- **Mehmet Kağan Kocadağ** bu hafta %4,0'dan %19,5'e çıktı; risk kalmadı.
- **Meriç Şenduran'ın payı** hâlâ çok yüksek. Önlem: kalan özellik işleri Samet'e ve Mehmet
  Kağan'a bırakılacak, Meriç inceleme ve entegrasyona ağırlık verecek.
- **İncelemesiz merge:** #42 ve #43 başka bir üye incelemeden merge edildi. CONTRIBUTING.md'ye
  göre her PR'ı bir ekip arkadaşı incelemeli; bundan sonra buna dikkat edilecek.
- **Firestore kuralları** canlıya PR merge edilmeden önce yayınlandı; #49 merge edildiği için
  şu an canlı kurallar ile `main` aynı.

## Gelecek hafta (7–13 Aralık)

- [ ] Samet Genç: #33, #34, #35 (en az birinin PR'ı)
- [ ] Yeni sohbet mesajı bildirimi (#41): Mehmet Kağan ile konuşulup atanacak
- [ ] Uygulamanın Android'deki adının `ogrenci_evim` yerine "Öğrenci Evim" olması (geçen haftadan
      kaldı)
- [ ] Aylık faturanın ve evden ayrılmanın ayrı deneme hesaplarıyla telefonda baştan sona denenmesi

## Halkla ilişkiler / tanıtım

Bu hafta için kayıtlı bir tanıtım paylaşımı yok.
