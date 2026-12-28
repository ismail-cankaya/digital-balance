# ADR-0004: Köprü yoksa sayaç iki dakika sonra durur

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Uzaktan kontrol durursa ya da kaldırılırsa kararan ekranı açacak parolayı kimse doğrulayamaz.

## Karar
Köprü iki dakika yoksa sayaç durur ve kararan ekran açılır; dönünce sürer. Uygulama güncellemesi bundan kısadır. Geçen süre haftalık özette "kapalı kaldı" diye görünür.

## Değerlendirilen seçenekler
- **Kararık bırakmak:** kimse bilgisayarı kullanamayabilirdi.
- **Hemen durmak:** her güncellemede sınır kalkardı.

## Sonuçlar
- **Sınır:** Windows yöneticisi olan biri uzaktan kontrolü durdurarak sınırı kaldırabilir. Taşımadan önce de böyleydi.
