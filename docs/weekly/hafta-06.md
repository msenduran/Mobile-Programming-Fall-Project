# Hafta 6 İlerleme Raporu (19–25 Ekim 2026)

**Proje:** Öğrenci Evim, öğrenci evleri için kira, fatura ve borç takibi
**Hazırlayan:** Meriç Şenduran (proje yürütücüsü)

> Bu rapor sonradan, GitHub geçmişinden çıkarılarak yazıldı.

## Özet

Konu 20 Ekim'de kesinleşti: aynı evde yaşayan öğrencilerin kira ve faturaları birlikte takip
ettiği, borç durumunu gördüğü ve ev sohbetinde konuştuğu bir uygulama. Aynı gün mimari doküman,
Flutter iskeleti ve veri modeli `main` dalına girdi. Vize prototipinin işleri issue olarak açıldı.

## Tamamlanan işler

| PR | Kim | Ne yapıldı |
|---|---|---|
| [#4](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/4) | Meriç Şenduran | README, `docs/architecture.md` (MVVM katmanları, klasör düzeni, paket seçimi), kod yerleşim kuralları |
| [#5](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/5) | Meriç Şenduran | Flutter uygulama iskeleti: provider, Türkçe/İngilizce dil dosyaları, tema |
| [#6](https://github.com/msenduran/Mobile-Programming-Fall-Project/pull/6) | Meriç Şenduran | Veri modeli (ev, üye, fatura, pay) ve SQLite tabloları; ana ekranda Faturalar / Borçlar / Sohbet sekmeleri |

### Öne çıkanlar

- **Firebase'e geçişe hazır tablolar:** kimlikler UUID, her satırda `house_id`, para kuruş
  cinsinden `int`, tarihler UTC milisaniye. Vize sonrası Firebase eklenince tablolar değişmeyecek.
- **Vize prototipi için 11 issue açıldı** (#7–#17): repository'ler, ekranlar, borç hesabı,
  bildirim. Ekranlar plandaki sahiplerine göre ayrıldı.

## Ekip üyelerinin durumu

| Üye | Bu hafta |
|---|---|
| Meriç Şenduran | Mimari, iskelet, veri modeli, issue'lar |
| Mehmet Kağan Kocadağ | Repo kurulumu ve geliştirme ortamı (plana göre) |
| Samet Genç | Repo kurulumu ve geliştirme ortamı (plana göre) |

## Gelecek hafta (26 Ekim – 1 Kasım)

- [ ] Kapsam, iş planı ve organizasyon şeması dokümanı (1. teslim: 1 Kasım 23:59)
- [ ] Repository katmanı

## Halkla ilişkiler / tanıtım

Bu hafta için kayıtlı bir tanıtım paylaşımı yok.
