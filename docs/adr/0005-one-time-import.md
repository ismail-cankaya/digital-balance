# ADR-0005: Eski veri bir kez taşınır, silinmez

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Kurallar, profiller, tatiller, görevler ve 90 günlük kullanım uzaktan kontrolün veritabanındaydı.

## Karar
Köprü ilk bağlantıda eski tabloları olduğu gibi yollar; motor aynı şemaya tek işlemde yazar ve taşındığını işaretler. Yarıda kalırsa hiçbir şey yazılmaz, sonraki bağlantıda yeniden denenir. Taşınana kadar kural değiştirilemez. Uzaktan kontrol eski tabloları silmez.

## Değerlendirilen seçenekler
- **Motorun eski dosyayı okuması:** iki programın iç şeması birbirine bağlanırdı.
- **Dışa aktarma dosyası:** kullanıcıya iş çıkarırdı.

## Sonuçlar
- Olumlu: 6.4.3'e dönülürse eski kurallar yerindedir.
- **Sınır:** dönülürse sonradan yapılan değişiklikler orada yoktur. Kaldırılıp yeniden kurulan motor boş başlar.
