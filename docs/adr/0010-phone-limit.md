# ADR-0010: Telefonun günlük süresini telefon sayar

- **Durum:** Kabul (1.5.0). Kullanım saatleri 1.8.0'da günlere ayrıldı: [ADR-0014](0014-phone-hours-per-day.md)
- **Tarih:** 2026-12-31
- **Karar veren:** Kullanıcı (süre ve kural uzaktan konsun); yöntem öneri

## Bağlam
Telefonda yalnız çocuk modu var: ebeveyn telefonu verirken başlatır. Çocuğun kendi telefonunda her gün kendiliğinden işleyen bir süre yok. Motor Windows içindir, telefonda çalışmaz.

## Karar
1. Süreyi telefonun kendisi sayar ve uygular (`PhoneLimit`). Bilgisayar kapalıyken de geçerlidir. Çocuk modunun erişilebilirlik hizmeti ve kapatan ekranı kullanılır, yeni izin istenmez.
2. Kural başka cihazdan konur. **Telefonun başında bir kez izin verilir**, bunun için çocuk modu parolası konmuş olmalıdır. Süre konmuşken izni kapatmak ve parolayı değiştirmek şimdiki parolayı ister.
3. Kural küçüktür: günlere göre süre, kullanım saatleri, her zaman açık uygulamalar. Bilgisayardaki görev, mola ve kategori yoktur.
4. Verilen süre günün süresinden önce harcanır, kullanım saati dışında da açar, ertesi güne kalmaz.
5. Aynı açılışta saat 5 dakikadan çok oynatılırsa geçen süreye güvenilir: tarihi ileri almak yeni gün getirmez.
6. Çocuk modu açıkken onun süresi geçerlidir, günlük süre işlemez.
7. Kapatan ekranda parmak izi yoktur: telefondaki parmak izi çocuğun olabilir.

## Değerlendirilen seçenekler
- **Bilgisayardaki sözleşmenin tamamını telefonda uygulamak:** kişi, hesap ve görev kavramları telefonda karşılıksız kalırdı.
- **Android'in aile denetimi (Family Link):** Google hesabı ve ayrı uygulama ister, buradan yönetilemez.
- **Kullanım istatistiği izni:** ikinci bir özel izin ister, uygulamayı kapatamaz.

## Sonuçlar
- **Sınır:** erişilebilirlik izni kapatılırsa ya da telefon güvenli modda açılırsa süre işlemez. Sayfa izni kapalı gösterir.
- **Sınır:** tarih değiştirilip telefon yeniden başlatılırsa yeni gün başlar.
- **Sınır:** bölünmüş ekranda karar en çok 6 saniye sürer.
