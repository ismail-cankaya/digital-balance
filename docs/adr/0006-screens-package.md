# ADR-0006: Ekranlar pakettir, uygulamadan dar bir arayüz ister

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Ekranlar uzaktan kontrolün ortak parçalarına (`rc_ui`: satırlar, kartlar, seçiciler, sayfa çerçevesi, bağlantı, Yönetici Modu penceresi, hata metinleri) bağlıydı. Paket `rc_ui`'ye bağlansa iki depo birbirini gerektirirdi.

## Karar
`packages/digital_balance_ui`, sabit commit ile alınır. Uygulamaya olan her bağ üç yoldan biriyle çözüldü:

1. **Uygulamanın işi olanlar** `BalanceHost` arayüzünden istenir: motora giden yol, Yönetici Modu penceresi, onay anahtarı, hata metni, parola sayfaları. Kurma kartı `BalanceInstaller`, telefonun çocuk modu `ChildModePhone` ister.
2. **Küçük görsel parçalar** (satır, kart, seçici, süre metni) pakete kopyalandı; görünüm aynı kaldı.
3. **Renk ve yazı** `Theme`'den gelir. Metinler paketin kendi `arb` dosyalarındadır.

Durum yönetimi `flutter_riverpod`'dur: ekranlar onunla yazılmıştı ve değiştirmek davranışı riske atardı.

## Değerlendirilen seçenekler
- **`rc_ui`'yi bağımlılık yapmak:** döngüsel bağımlılık.
- **Ortak bir üçüncü paket:** küçük parçalar için üç depoda sürüm eşlemek gerekirdi.
- **Ekranları yeniden yazmak:** bu adımda tasarım değişmeyecekti.

## Sonuçlar
- Olumlu: ekranlar uzaktan kontrol olmadan sınanır.
- **Maliyet:** görsel parçalar iki yerdedir; uygulamanın görünümü değişirse burası da güncellenir.
- **Sınır:** uygulamanın `flutter_riverpod` ana sürümü paketinkiyle aynı olmalıdır.
