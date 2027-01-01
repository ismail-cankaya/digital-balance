# ADR-0016: Windows'un kapatma yolları geçici olarak kapatılır, eski değerler önce dosyaya yazılır

- **Durum:** Kabul (1.9.0)
- **Tarih:** 2027-01-01
- **Karar veren:** Kullanıcı (Başlat, Ctrl+Alt+Del ve kasa düğmesi de kapansın); yöntem öneri

## Bağlam
[Kapatma şifresi](0015-password-for-shutdown.md) yalnız kendi ekranımızdaki düğmeleri kapsıyordu. Başlat menüsünden, Ctrl+Alt+Del ekranından ya da kasadaki düğmeden bilgisayar yine şifresiz kapanıyordu.

## Karar
1. Ayar açıkken ve bütün ekran karartılmışken şunlar değişir:

| Yol | Windows ayarı |
|---|---|
| Başlat ve Ctrl+Alt+Del: kapat, yeniden başlat, uyut | hesabın `Explorer\NoClose` ilkesi |
| Oturumu kapat | hesabın `Explorer\NoLogoff` ilkesi |
| Ctrl+Alt+Del: kilitle | hesabın `System\DisableLockWorkstation` ilkesi |
| Kullanıcı değiştir | `System\HideFastUserSwitching` ilkesi |
| Oturum açma ekranında kapatma | `System\shutdownwithoutlogon` ilkesi |
| Kasadaki düğmeye kısa basma | güç planında düğmenin eylemi, prizde ve pilde |

2. Başlat menüsü açılınca odak karartma ekranına geri alınır.
3. Eski değerler değiştirilmeden önce `sealed.json` dosyasına yazılır. Yazılamazsa hiçbir ayar değişmez.
4. Eski değerler karartma kalkınca, doğru paroladan sonra bir dakika, hizmet durunca, başlayınca ve kaldırılırken geri konur. Elektrik kesilirse bir sonraki açılışta döner.
5. Ayarı bu arada başkası değiştirdiyse onunki kalır.
6. Oturum kilitlenirse yalnız kapatma gizli kalır. Kullanıcı değiştirme geri gelir, yoksa bilgisayarın sahibi kendi hesabını açamazdı. Süre yeniden gelince o da biter.
7. Hesabın oturumu kapalıysa onun ayarları, oturumu açılınca geri konur. Kaldırırken beklenmez, kayıt defteri geçici olarak açılır.

## Değerlendirilen seçenekler
- **Ayarları hep kapalı tutmak:** süre varken de bilgisayar kapatılamazdı.
- **Klavye kancası:** Ctrl+Alt+Del'i yakalayamaz, oyunlarla çakışır.
- **Gelen kapatmayı iptal etmek:** güncellemeleri de bozar, kaydedilmemiş iş kaybolabilir.

## Sonuçlar
- **Sınır:** düğmeye basılı tutmak ve fişi çekmek engellenemez. Windows yöneticisi bu ayarları geri alabilir. **Koruma** sayfasında yazar.
- **Sınır:** karartma sürerken ekran uzaktan kilitlenemez. Ekran zaten kapalıdır.
- **Sınır:** Windows bazı ilkeleri ancak menü yeniden açılınca okuyabilir. Gerçek cihazda henüz denenmedi.
