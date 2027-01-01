# Elle denenecekler

Otomatik testler süre motorunu, sözleşmeyi, taşımayı ve ekranları kapsar. Aşağıdakiler gerçek cihaz ister; **hiçbiri 1.0.0 ile henüz denenmedi**.

## Bilgisayar: geçiş

1. Uzaktan Kontrol 6.4.3'te sınırları, profilleri, bugünkü süreleri ve haftalık özeti not alın.
2. 6.5.0'a güncelleyin. **Dijital denge** sayfası kurulu olmadığını ve sınırların uygulanmadığını söylemeli.
3. **Kur**'a basın. Not aldıklarınız aynı olmalı.
4. Ebeveyn parolası eskisi gibi çalışmalı.
5. Telefondan aynı liste görünmeli.

## Bilgisayar: sınırlar

1. 1 dakikalık sınır koyun: `warn`, `lock`, `dim`, `sleep` eylemlerini ayrı ayrı deneyin.
2. Ekran kararınca: ebeveyn parolası, yanlış parola, "Ek süre iste", telefondan süre verme.
3. Engelli uygulama açın; ödev saatini ve zorunlu molayı deneyin.
4. İkinci ekran bağlıyken karartma ikisini de kaplamalı.
5. Hesap değiştirin, bilgisayarı uyutup uyandırın, yeniden başlatın: süre kaldığı yerden sürmeli.
6. `sc.exe stop rc-service` benzeri bir durdurmadan iki dakika sonra kararan ekran açılmalı; uzaktan kontrol dönünce sınır sürmeli.

## Bilgisayar: kurma

1. Güncelleme: aynı sürümü yeniden kurun, veriler kalmalı.
2. Kaldırın: hizmet, program klasörü ve veri klasörü gitmeli, uzaktan kontrol çalışmayı sürdürmeli.

## Ekranlar (1.1)

1. Telefonda ve bilgisayarda: çubuktan cihaz, sonra kişi değiştirin; değişiklik yalnız seçilene gitmeli ve altta "Cihaz, Kişi: …" yazmalı.
2. **Başka süre ver → Özel süre** ile 1 saat 10 dakika verin; bilgisayarda kalan süre o kadar artmalı. 1.0.0 motorunda yalnız 15, 30 dakika ve 1 saat görünmeli.
3. Süre, saat ve tarih silindirini telefonda parmakla ve TalkBack'le, bilgisayarda fare tekerleği ve klavyeyle deneyin; büyük yazıda da.
4. Bilgisayarı kapatın: çubuk durmalı, başka cihaz seçilebilmeli.

## Kardeşime verdim (1.2)

1. Kendi sayfanızda **Bu hesabı kardeşim de kullanıyor**u açın, kardeşinizin hesabını seçin: parola bir kez sorulmalı, kuralları profilde aynen durmalı.
2. **Kardeşime verdim**: sayfadan, tepsi menüsünden ve telefonun hızlı ayar düğmesinden deneyin; parola istememeli, süre işlemeli.
3. Kardeşinizin hesabında 5 dakika, sizin hesabınızda verilmişken 5 dakika kullanın: toplam 10 dakika görünmeli.
4. **Geri aldım** parola istemeli; sonra süre durmalı. Bilgisayar yeniden başlayınca durum değişmemeli.
5. Süre dolunca sizin hesabınızda da ekran kararmalı ve parolanızla açılmalı.
6. Anahtarı kapatın: kardeşinizin kuralları kendi hesabında sürmeli.

## İki bilgisayar: ortak süre (1.6)

1. İki bilgisayarda da 1.6.0 kurulu olsun. Birinde kişinin **Süre** sayfasından öbürünü ekleyin: ikisinde de **Bağlı** yazmalı, günlük süre aynı olmalı.
2. Birinde 5 dakika kullanın: öbüründe kalan süre bir dakika içinde 5 dakika azalmalı.
3. Birinden 15 dakika verin: ikisinde de artmalı.
4. Birini kapatın: öbüründe onun süresi sayılmaya devam etmeli.
5. Modemi yeniden başlatın ya da bir bilgisayarın adresini değiştirin: birkaç dakikada yeniden **Bağlı** yazmalı.
6. **Kaldır**: ikisinden de kalkmalı.

## Tarayıcı siteleri (1.7)

1. Chrome ve Edge'de YouTube ve poki.com açın: kişinin uygulama listesinde ayrı görünmeli.
2. Oyunlara 1 dakika koyun, poki.com'da bekleyin: ekran kararmalı. **Sekmeyi kapat** sekmeyi kapatmalı ve ekran açılmalı.
3. Bir siteyi engelleyin: açınca ekran kararmalı, başka sitede açık kalmalı.
4. YouTube'da videoyu tam ekran yapın: YouTube'dan saymaya devam etmeli.
5. Adres çubuğuna başka adres yazıp Enter'a basmadan bekleyin: açık olan site sayılmalı.
6. Ödev saatinde eba.gov.tr açık kalmalı.
7. Varsa Firefox, Brave ve Opera ile deneyin.

## Kullanım saatleri (1.8)

1. Haftaya farklı saatler koyun, birini başka günlere kopyalayın, kaydedip yeniden açın: aynı görünmeli.
2. Bugünü **Kapalı** yapın: ekran kararmalı ve bir sonraki açılış yazmalı.
3. Kapalı günde 15 dakika verin: ekran açılmalı, süre bitince yeniden kararmalı.
4. Dünü 22:00–02:00, bugünü **Kapalı** yapın: gece 02:00'ye kadar açık kalmalı.
5. Eski bir uygulamadan saatleri değiştirin: kapalı gün kapalı kalmalı.
6. Ödev saatini iki güne ayrı koyun: yalnız o saatlerde ders olmayan uygulama kararmalı.
7. Telefona güncellemeden önce 08:00–21:00 koyun, güncelleyin: yedi günde de aynı saat görünmeli.
8. Telefonun bugününü **Kapalı** yapın: ekran kapanmalı ve ne zaman açılacağını yazmalı.

## Kapatma şifresi (1.9)

1. **Ebeveyn parolası** sayfasında **Kapatmadan önce şifre sor**'u açın: şifre istemeli.
2. Süreyi doldurun, **Bilgisayarı kapat**'a iki kez basın: şifre sorulmalı. Yanlış yazın: kalan deneme yazmalı.
3. **Vazgeç**'e basın: düğmeler geri gelmeli.
4. Doğru şifreyle **Hesap değiştir**'i deneyin: oturum açma ekranı gelmeli. Geri dönünce ekran hâlâ karanlık olmalı.
5. Doğru şifreyle **Bilgisayarı kapat**'ı deneyin: bilgisayar kapanmalı.
6. Yalnız bir oyuna süre koyup doldurun: kapatma şifre istememeli.
7. Ayarı kapatın: şifre istemeli, sonra kapatma yine serbest olmalı.

## Öteki kapatma yolları (1.9)

Önce bilgisayarın güç düğmesi ayarına bakın ve not edin: **Denetim Masası → Güç Seçenekleri → Güç düğmelerinin yapacaklarını seçin**.

1. **Kapatmadan önce şifre sor** açıkken süreyi doldurun. Windows tuşuna basın: Başlat açılsa da hemen kapanmalı, güç düğmesi kapatmamalı.
2. Ctrl+Alt+Del: **Kilitle**, **Kullanıcı değiştir** ve kapatma görünmemeli.
3. Kasadaki düğmeye kısa basın: bir şey olmamalı.
4. Telefondan süre verin: üçü de eski hâline dönmeli. Güç düğmesi ayarı not ettiğinizle aynı olmalı.
5. Yeniden karartın, doğru şifreyle **Hesap değiştir**'i seçin: kendi hesabınız görünmeli.
6. Karartılmışken telefondan yeniden başlatın: açılınca ayarlar eski hâlinde olmalı.
7. Karartılmışken Dijital dengeyi kaldırın: ayarlar eski hâline dönmeli.

## Telefon: günlük süre

1. Telefonda anahtarı açın, bilgisayardan 6 dakika koyun. 5 dakika ve 1 dakika kala haber gelmeli, sonra ekran kapanmalı.
2. Kapalıyken arama gelmeli ve açılmalı; her zaman açık uygulama açılmalı.
3. Bilgisayardan 15 dakika verin: ekran birkaç saniyede açılmalı. Aynısını telefonda parolayla deneyin.
4. Telefonun tarihini bir gün ileri alın: süre yenilenmemeli.
5. Telefonu yeniden başlatın: kullanılan süre aynı kalmalı.
6. Bir gün kullanıp pil tüketimine bakın.

## Telefon: çocuk modu

1. 6.4.3'te seçili uygulamalar, süre ve parola güncellemeden sonra aynı olmalı.
2. Başlatın: seçilmeyen uygulama kapanmalı, bildirim gölgesi açılmamalı.
3. Süre dolunca ekran örtülmeli; parola ve parmak iziyle çıkın.
4. Mod açıkken telefonu yeniden başlatın: mod sürmeli.
5. Hızlı ayar kutusundan ve ana ekran kısayolundan başlatın.
