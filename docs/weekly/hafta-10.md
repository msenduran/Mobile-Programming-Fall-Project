# Hafta 10 İlerleme Raporu (16–22 Kasım 2026)

**Proje:** Öğrenci Evim, öğrenci evleri için kira, fatura ve borç takibi
**Dönem:** Vize sonrası 1. hafta (vize haftası: 9–15 Kasım)
**Hazırlayan:** Meriç Şenduran (proje yürütücüsü)

## Özet

Bu hafta vize prototipinin veri katmanı ve iş mantığı tamamlandı. Ev ve fatura repository'leri,
kim kime borçlu hesabı ve yaklaşan fatura için yerel bildirim `main` dalına merge edildi. Sırada
bu katmanı kullanacak ekranlar var (ev oluşturma, fatura listesi ve formu, borç özeti).

## 1. tur sunum (19 Kasım)

Ekip, dersteki 1. tur sunumunu 19 Kasım'da yaptı. Slaytlar:
[`docs/presentations/2026-11-19-sunum-1.pdf`](../presentations/2026-11-19-sunum-1.pdf) (15 slayt).

| Bölüm | İçerik |
|---|---|
| Problem ve çözüm | Ortak evde kira ve faturalar mesajlarda kayboluyor; uygulama: eve katıl, faturayı ekle, borcu gör, haberdar ol. Hedef kitle 2–6 kişilik öğrenci evleri. |
| Kapsam | Çekirdek (ev ve davet kodu, fatura takibi, borç özeti, bildirim, sohbet), ekler (nöbet çizelgesi, alışveriş listesi), uzak gelecek (ev/oda ilanı) |
| Yol haritası | Vize prototipi yalnızca SQLite; vize sonrası SQLite + Firebase senkronizasyon ve sohbet; final öncesi ekler, test, dil desteği, video |
| Mimari | MVVM katmanları (Ekran → ViewModel → Repository → Uygulama → Servis); repository kalıbı `HouseRepository` kod örneğiyle |
| Teknoloji ve veri modeli | provider, Navigator, sqflite, Firebase, shared_preferences, http, intl; Firebase'e hazır tablolar (UUID, `house_id`, kuruş) |
| Ekip ve durum | Roller; tamamlananlar ve sıradaki işler; emülatörde çalışan iskelet uygulamanın ekran görüntüleri |

Sunumdaki "Sırada" listesinden borç hesabı ve yaklaşan ödeme bildirimi aynı hafta bitti (#22, #23).

## Tamamlanan işler

| Issue | PR | Kim | Ne yapıldı |
|---|---|---|---|
| #7 | [#20](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/20) | Meriç Şenduran | `HouseRepository`: ev oluşturma, 6 haneli davet koduyla eve katılma |
| #11 | [#21](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/21) | Meriç Şenduran | `BillRepository`: faturayı üyeler arasında eşit paylara bölme, "faturayı ben ödedim" ve "payımı ödedim" işaretleme, silme |
| #15 | [#22](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/22) | Meriç Şenduran | `calculateDebts`: ödenmiş faturalardan kim kime ne kadar borçlu hesabı; iki kişi arasındaki karşılıklı borçlar birbirinden düşülür |
| #17 | [#23](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/23) | Meriç Şenduran | Son ödeme tarihinden bir gün önce 10:00'da yerel bildirim; fatura ödenince veya silinince iptal edilir; Android 13+ bildirim izni |

### Öne çıkanlar

- **Borç hesabı veritabanından bağımsız bir saf fonksiyon** (`lib/domain/debt_calculator.dart`).
  Bu sayede veritabanı olmadan test edilebiliyor. 11 birim testi var: borç yok, ödenmemiş
  fatura, tek ödeyen, birbirini götüren borçlar, yön değiştiren borç vb.
- **Bildirimler repository'ye bağlandı.** Fatura eklenince hatırlatma kendiliğinden kuruluyor,
  ekranları yazanların ayrıca bir şey yapması gerekmiyor.
- **Paket seçimi:** `flutter_local_notifications` 22.3.3. 23.0 sürümü birkaç gün önce çıktığı
  için oturmuş olan 22.x seçildi. Gerekçesi `docs/architecture.md` dosyasındaki stack tablosunda.
- **Emülatörde test edildi** (`Medium_Phone_API_37.0`). Hatırlatma Android'in alarm listesinde
  doğru saatte (23 Kasım 10:00) göründü, saat ileri alınınca bildirim geldi.
  Ekran görüntüleri `docs/screenshots/` klasöründe:

| İzin penceresi | Hatırlatma bildirimi | Uygulama açılışı |
|---|---|---|
| ![izin](../screenshots/17-notification-permission.png) | ![bildirim](../screenshots/17-bill-reminder.png) | ![uygulama](../screenshots/17-app-launch.png) |

## Sayılarla

- Bu hafta 4 issue kapandı, 4 PR merge edildi.
- Bu haftaki commit'lerde yaklaşık 1340 satır eklendi.
- Testler: 57 test, hepsi geçiyor (`flutter test`). `flutter analyze` hata vermiyor.
- Kod: `lib/` altında yaklaşık 1090 satır (otomatik üretilen dil dosyaları hariç),
  `test/` altında yaklaşık 810 satır.

## Ekip üyelerinin durumu

| Üye | Bu hafta | Üzerindeki iş |
|---|---|---|
| Meriç Şenduran | #7, #11, #15, #17 tamamlandı (yukarıda) | Entegrasyon, kod incelemesi |
| Mehmet Kağan Kocadağ | GitHub'da bu haftaya ait kod kaydı yok | #12 Para ve tarih biçimlendirme (atandı, henüz PR yok) |
| Samet Genç | #8 için [#24](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/24) açıldı (22 Kasım) | #8 Mevcut ev ve üyeyi hatırlayan `PreferencesService` |

## Plana göre durum

İş planında (`docs/scope-and-work-plan.pdf`) 7. ve 8. haftaya konan ekranlar henüz yapılmadı.
Bunların hepsi #8 ve #12'ye bağlı:

| Issue | İş | Planda kimde | Neyi bekliyor |
|---|---|---|---|
| #9 | Ev oluşturma ve davet koduyla katılma ekranları | Samet Genç | #8 |
| #10 | Ayarlar: üye değiştirme (prototip demosu için) | Samet Genç | #8 |
| #13 | Fatura listesi ve fatura detayı | Mehmet Kağan Kocadağ | #12 |
| #14 | Fatura ekleme formu | Mehmet Kağan Kocadağ | #12 |
| #16 | Borç özeti ekranı | Samet Genç | #12 (+ #15, tamamlandı) |

Planda Mehmet Kağan'a verilen yerel bildirim (#17) bu hafta Meriç Şenduran tarafından yapıldı.
Planda Mehmet Kağan'a 2. vize sonrası haftasında verilen "bildirimlerin yeni veriye uyarlanması"
işi aynen duruyor.

## Riskler ve alınacak önlemler

- **Katkı oranı:** GitHub contributor listesinde şu an yalnızca `msenduran` görünüyor. Proje,
  her üyenin contributor olmasını ve kodun en az %5'ini yazmasını şart koşuyor. Önlem: #8 ve
  #12 bitince #9, #10, #13, #14 ve #16 plandaki sahiplerine verilecek; diğer üyelerin işleri
  yeniden üstlenilmeyecek.
- **Vize prototipi gecikmesi:** Ekranlar #8 ve #12'yi bekliyor. Önlem: iki issue için bu hafta
  bir son tarih belirlenecek.
- **Firebase geçişi** (vize sonrası 1. hafta planı) ekranlar bitmeden başlamayacak. Önce SQLite
  prototipi tamamlanacak.

## Gelecek hafta (23–29 Kasım)

- [ ] #8 `PreferencesService` (Samet Genç)
- [ ] #12 Para ve tarih biçimlendirme (Mehmet Kağan Kocadağ)
- [ ] #9, #10, #13, #14, #16 ekranlarına başlanması (plandaki sahipleri)
- [ ] Uygulamanın Android'deki adının `ogrenci_evim` yerine "Öğrenci Evim" olması (Meriç Şenduran)
- [ ] Önceki haftaların raporlarının `docs/weekly/` klasörüne eklenmesi (Meriç Şenduran)

## Halkla ilişkiler / tanıtım

Bu hafta için kayıtlı bir tanıtım paylaşımı yok.
