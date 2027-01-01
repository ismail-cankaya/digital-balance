# ADR-0015: Kapatma şifresi yalnız sorulan işe yarar

- **Durum:** Kabul (1.9.0)
- **Tarih:** 2027-01-01
- **Karar veren:** Kullanıcı (karartılmış ekranda kapatma şifre istesin); yöntem öneri

## Bağlam
Kararan ekrandaki **Bilgisayarı kapat** ve **Hesap değiştir** herkese açıktı. Kimse bilgisayarın başında kilitli kalmasın diye öyleydi. Ekran kararınca bilgisayarı kapatıp açmak ya da başka hesaba geçmek isteyen için bu bir kaçış yoludur.

## Karar
1. **Kapatmadan önce şifre sor** ayarı bilgisayarın tamamı içindir ve kapalı gelir. Yeni `balance_options` tablosunda durur, `balance.get` ve `balance.accounts` yanıtında `shutdownLock` olarak görünür.
2. Ekran `Power` alanıyla hangi parolanın sorulacağını öğrenir: ebeveyn parolası, yoksa seçilen Windows yöneticisininki. Parolayı yine köprü doğrular ([ADR-0003](0003-passwords-stay-in-the-bridge.md)).
3. Yardımcı parolayı `action` ile yollar (`shutdown`, `switch`). Doğruysa yanıt `allow` olur ve yardımcı yalnız o işi yapar. Ekran açılmaz, süre eklenmez.
4. Yanlış denemeler ekranı açma denemeleriyle aynı sayaçtadır: 5 yanlışta 5 dakika.
5. Yalnız bir uygulama karartılmışsa sorulmaz. Bilgisayar zaten kullanılabiliyordur.
6. Doğrulanacak hesap kalmadıysa sorulmaz. Yoksa bilgisayarı kimse kapatamazdı.
7. Ayarı açmak ve kapatmak `proof` ister. Parolayı köprü sorar.
8. Kapatma yine zorlanmaz. Kaydedilmemiş iş varsa Windows sorar.

## Değerlendirilen seçenekler
- **Parolayla önce ekranı açmak:** kapatmak isteyen ebeveyn ekranı da açmış olurdu.
- **Ayarı köprüde saklamak:** köprü yokken ekran neyi soracağını bilemezdi.

## Sonuçlar
- Günlüğe parolayla kapatma ve hesap değiştirme yazılır (`power` olayı).
- **Sınır:** düğmeye basılı tutmak ve fişi çekmek engellenemez.
