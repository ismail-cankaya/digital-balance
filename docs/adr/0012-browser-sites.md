# ADR-0012: Tarayıcıdaki site adres çubuğundan okunur

- **Durum:** Kabul (1.7.0)
- **Tarih:** 2026-12-31
- **Karar veren:** Kullanıcı (Dijital denge siteleri de görsün); yöntem öneri

## Bağlam
Oyun ve videoların çoğu tarayıcıda açılıyor. Motor bunları tarayıcının süresi sayıyordu: oyun sınırı tarayıcı oyununa işlemiyor, tarayıcı Ders yapılınca her site açılıyordu.

## Karar
1. Oturum yardımcısı öndeki tarayıcının adres çubuğunu Windows'un erişilebilirlik arayüzüyle (UI Automation) okur. Tarayıcıya eklenti kurulmaz, ağ dinlenmez, sayfanın içine bakılmaz.
2. Yalnız **sitenin adı** alınır. Sayfanın adresi ve başlığı yardımcıdan çıkmaz.
3. Ayrı sayılan siteler: ebeveynin seçtikleri ve programdaki kısa liste. Ötekilerin adı hiçbir yere yazılmaz, süreleri tarayıcınındır.
4. Site `site:<ad>` kimlikli bir uygulama gibidir. Süre, engel, istisna ve kategori aynı yollardan geçer. Tarayıcının sınırı sitelerini de kapsar.
5. **Yeni uygulama onayı** siteleri sormaz, tarayıcıyı sorar.
6. Kategorisi bilinmeyen site tarayıcının kategorisindedir.
7. Site kapalıyken ekranda **Sekmeyi kapat** düğmesi vardır.

## Değerlendirilen seçenekler
- **Tarayıcı eklentisi:** çocuk kaldırabilir, her tarayıcıya ayrı yazılır.
- **DNS ya da ağ üzerinden:** öndeki sekmeyi bilmez. Site kapatmak zaten Güvenlik ağının işi.
- **Pencere başlığından tahmin:** sayfa başlığını istediği gibi yazar.
- **Bütün siteleri kaydetmek:** süre için gerekmez, çocuğun gezinme geçmişi olurdu.

## Sonuçlar
- **Değişen davranış:** var olan oyun, video ve sohbet sınırları artık tarayıcıdaki siteleri de sayar. Ders yapılmış tarayıcıda bilinen oyun ve video siteleri ödev saatinde kapanır.
- **Sınır:** listede olmayan tarayıcıda site okunmaz, süre tarayıcınındır.
- **Sınır:** yalnız öndeki sekme sayılır. Arkada çalan video sayılmaz.
- **Sınır:** yardımcı kapatılırsa son site sürer. Kesin engel Güvenlik ağıdır.
