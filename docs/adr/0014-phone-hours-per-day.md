# ADR-0014: Telefonun kullanım saatleri de günlere göredir

- **Durum:** Kabul (1.8.0)
- **Tarih:** 2027-01-01
- **Karar veren:** Kullanıcı (telefon ve bilgisayar aynı sayfadan ayarlansın); biçim öneri

## Bağlam
Telefonda her gün aynı tek saat aralığı vardı. Bilgisayarda günlere ayrı aralıklar konuyor ve sayfası hazır.

## Karar
1. Telefon da saatleri bilgisayardaki biçimde tutar: `windows` ve `closed`. Sayfa ikisinde aynıdır.
2. Telefondaki eski tek aralık, uygulama güncellenince kendiliğinden bütün günlere konur.
3. Eski uygulama yalnız `from` ve `to` yollar. Bunlar ona gösterilenle aynıysa günlerin saatleri değişmez.
4. Telefondaki uygulama eskiyse saat görünür ama değişmez, sayfa güncellemeyi söyler.
5. Kapanan ekranda ve sayfada bir sonraki açılış yazar.

## Değerlendirilen seçenekler
- **Eski pencereyi de tutmak:** iki ayrı düzenleme yolu kalırdı.
- **Aralıkları dakika sayısıyla yollamak:** bilgisayardaki sözleşmeden ayrılırdı.

## Sonuçlar
- **Sınır:** 1.8.0'dan önceki sürüme dönülürse telefonda saat sınırı kalmaz, yeniden konması gerekir.
