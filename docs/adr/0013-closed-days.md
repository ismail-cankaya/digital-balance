# ADR-0013: Kapalı gün saatlerin içinde bir işarettir

- **Durum:** Kabul (1.8.0)
- **Tarih:** 2027-01-01
- **Karar veren:** Kullanıcı (gün tamamen kapatılabilsin); yöntem öneri

## Bağlam
Kullanım saatinde aralığı olmayan gün serbesttir. Bir günü tümüyle kapatmanın yolu yoktu. Günlere ayrı saat verilince 20 aralık da az geliyordu.

## Karar
1. Kapalı günler, kuralın saat listesinde başı ve sonu -1 olan bir satırdır. Veritabanı şeması değişmez.
2. Sözleşmede ayrı alandır: `closed: [6, 7]`. Eski uygulama onu saat sanmaz.
3. Önceki geceden sarkan saat kapalı günde de geçer. 22:00–02:00 yarıda kesilmez.
4. Haftanın yedi günü birden kapatılamaz.
5. En çok aralık 60'tır ve `hoursMax` ile bildirilir. Alan yoksa uygulama **Kapalı**yı göstermez.
6. Eski uygulama saatleri değiştirirse, yeni saat almayan kapalı gün kapalı kalır.

## Değerlendirilen seçenekler
- **00:00–00:01 gibi kısa aralık:** bir dakika açık kalır, ekranda da tuhaf görünür.
- **Günlük süreyi 0 yapmak:** günlük süre koymayan için çalışmaz, saatlerle karışır.
- **Yeni sütun:** aynı kural iki yerde tutulurdu.

## Sonuçlar
- **Bugün uygulama** ve ek süre kapalı günde de çalışır.
- **Tatil** cumartesi sayılır. Cumartesi kapalıysa tatil boyunca kapalıdır. Sekiz günden uzunsa ekran ne zaman açılacağını yazmaz.
- **Sınır:** yalnız kapalı gün varsa 1.7 ve öncesinin uygulaması kullanım saati yokmuş gibi gösterir. Kural yine işler.
