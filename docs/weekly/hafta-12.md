# Hafta 12 İlerleme Raporu (30 Kasım – 6 Aralık 2026)

**Proje:** Öğrenci Evim
**Dönem:** Vize sonrası 3. hafta
**Hazırlayan:** Meriç Şenduran (proje yürütücüsü)

> Hafta devam ediyor; 2 Aralık itibarıyla yazıldı.

## Özet

Vize prototipi ilk kez baştan sona çalışıyor: ev oluşturma veya davet koduyla katılma, fatura
ekleme, "faturayı ben ödedim" / "payımı ödedim" ve kim kime borçlu. #24 ve #25 incelenip merge
edildi, ardından beş ekran (#9, #10, #13, #14, #16) yazıldı ve üç PR olarak açıldı.

## Tamamlanan işler

| Issue | PR | Kim | Durum | Ne yapıldı |
|---|---|---|---|---|
| #8 | [#24](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/24) | Samet Genç | Merge edildi | `PreferencesService` |
| #12 | [#25](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/25) | Mehmet Kağan Kocadağ | Merge edildi | Para ve tarih biçimlendirme |
| #9, #10 | [#26](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/26) | Meriç Şenduran | İncelemede | Karşılama, ev oluşturma ve katılma ekranları; ayarlarda üye değiştirme, ev arkadaşı ekleme, davet kodu |
| #13, #14 | [#27](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/27) | Meriç Şenduran | İncelemede | Fatura listesi (geciken faturalar kırmızı), fatura detayı ve kişi başı paylar, fatura ekleme formu |
| #16 | [#28](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/28) | Meriç Şenduran | İncelemede | Borçlar sekmesi: "Borcun" / "Alacağın" ve evdeki tüm borçlar |

### Öne çıkanlar

- **`SessionViewModel`:** aktif ev ve üye uygulama genelinde tutuluyor ve `PreferencesService`
  ile saklanıyor. Uygulama kapanıp açılınca aynı evde açılıyor.
- **Her sekme kendi ViewModel'ini kuruyor**, sekme her açıldığında veriler yeniden yükleniyor.
  Böylece fatura ödenince borçlar sekmesi kendiliğinden güncelleniyor.
- **Testler:** sahte (`Fake`) ev ve fatura repository'leriyle widget testleri yazıldı. Boş alan ve
  yanlış davet kodu hataları, form doğrulaması, ödeme akışı ve borç listesi test ediliyor.
- **Emülatörde denendi** (`Medium_Phone_API_37.0`):

| Karşılama | Davet kodu | Ayarlar |
|---|---|---|
| ![karşılama](../screenshots/12-welcome.png) | ![davet kodu](../screenshots/12-invite-code.png) | ![ayarlar](../screenshots/12-settings.png) |

| Fatura listesi | Fatura detayı | Borçlar |
|---|---|---|
| ![liste](../screenshots/12-bill-list.png) | ![detay](../screenshots/12-bill-detail.png) | ![borçlar](../screenshots/12-balances.png) |

## Sayılarla

- 2 PR merge edildi, 3 PR açıldı (#26–#28).
- Açılan PR'larda `lib/` altında yaklaşık 1785, `test/` altında yaklaşık 780 satır ekleniyor
  (otomatik üretilen dil dosyaları hariç).
- Testler: 112 test, hepsi geçiyor. `flutter analyze` hata vermiyor.

## Plana göre değişiklik

Ekranlar iş planında Samet'e (#9, #10, #16) ve Mehmet Kağan'a (#13, #14) verilmişti. Plan yaklaşık
4 hafta geride kaldığı ve Firebase geçişine başlamak gerektiği için bu hafta Meriç Şenduran
tarafından yazıldı.

## Riskler ve alınacak önlemler

- **Katkı oranı (kritik):** #26–#28 merge edilince `app/` kodunda (üretilen dil dosyaları hariç)
  payların yaklaşık olarak şöyle olması bekleniyor: Meriç Şenduran %94, Mehmet Kağan Kocadağ %4,3,
  Samet Genç %1,8. Ödev her üyenin en az %5 yazmasını şart koşuyor. Önlem: Firebase geçişinin ve
  ek özelliklerin işleri Mehmet Kağan ve Samet'e verilecek, Meriç Şenduran yeni kod yerine
  inceleme ve entegrasyona ağırlık verecek. Katkı oranları her hafta bu raporda izlenecek.
- **Firebase geçişi** (plana göre vize sonrası 1–2. hafta) henüz başlamadı.

## Gelecek hafta (7–13 Aralık)

- [ ] #26, #27, #28'in incelenip merge edilmesi
- [ ] Firebase Auth + Firestore kurulumu (Meriç Şenduran)
- [ ] Faturaların, evin ve üyeliğin Firestore'a taşınması: yeni issue'lar açılıp Mehmet Kağan ve
      Samet'e atanacak
- [ ] Uygulamanın Android'deki adının `ogrenci_evim` yerine "Öğrenci Evim" olması

## Halkla ilişkiler / tanıtım

Bu hafta için kayıtlı bir tanıtım paylaşımı yok.
