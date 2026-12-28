# ADR-0008: Uygulamadan sabit sürüm ve özetle kurulur

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Motor yalnız istenen bilgisayara kurulmalı; indirilen dosya SYSTEM olarak çalışır.

## Karar
Uzaktan kontrolün **Ayarlar → Bu PC'ye erişim → Dijital denge** sayfasındaki **Kur**, dosyayı GitHub sürüm sayfasından indirir, SHA-256 özetini uygulamaya yazılı olanla karşılaştırır ve Windows yönetici onayıyla kurar. Kaldırınca veriler de silinir.

## Değerlendirilen seçenekler
- **En yeni sürümü indirmek:** depoyu ele geçiren her bilgisayarda SYSTEM olurdu.
- **Uygulamanın kurulumuna koymak:** motoru istemeyene de inerdi.

## Sonuçlar
- **Sınır:** 6.5.0'a geçen bilgisayarda motor kurulana kadar sınırlar uygulanmaz; sayfa bunu söyler.
- **Sınır:** yeni motor sürümü, özeti taşıyan yeni uygulama sürümü ister.
