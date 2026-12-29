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
2. **Süre ver → Özel süre** ile 1 saat 10 dakika verin; bilgisayarda kalan süre o kadar artmalı. 1.0.0 motorunda yalnız 15, 30 dakika ve 1 saat görünmeli.
3. Süre, saat ve tarih silindirini telefonda parmakla ve TalkBack'le, bilgisayarda fare tekerleği ve klavyeyle deneyin; büyük yazıda da.
4. Bilgisayarı kapatın: çubuk durmalı, başka cihaz seçilebilmeli.

## Telefon: çocuk modu

1. 6.4.3'te seçili uygulamalar, süre ve parola güncellemeden sonra aynı olmalı.
2. Başlatın: seçilmeyen uygulama kapanmalı, bildirim gölgesi açılmamalı.
3. Süre dolunca ekran örtülmeli; parola ve parmak iziyle çıkın.
4. Mod açıkken telefonu yeniden başlatın: mod sürmeli.
5. Hızlı ayar kutusundan ve ana ekran kısayolundan başlatın.
