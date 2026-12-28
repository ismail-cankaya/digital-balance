# Windows'ta kurma ve kaldırma

> Bu sürüm gerçek bir bilgisayarda henüz denenmedi. Önce geri yükleme noktası oluşturun.

## Kur

Uzaktan Kontrol 6.5.0 ile: **Ayarlar → Bu PC'ye erişim → Dijital denge → Kur**. Dosya indirilir, doğrulanır, Windows yönetici onayı sorar.

Elle, **Terminal (Yönetici)** içinde:

```powershell
.\digitalbalance.exe install
.\digitalbalance.exe status
```

Program `C:\Program Files\Digital Balance`, veriler `C:\ProgramData\DigitalBalance` klasöründedir. Aynı komut yeni sürümle çalıştırılınca günceller, veriler kalır.

Uzaktan Kontrol 6.4 ya da öncesinden gelen kurallar, profiller, süreler ve kullanım kaydı ilk bağlantıda kendiliğinden taşınır. Ebeveyn parolası Uzaktan Kontrol'dedir, değişmez.

## Kaldır

Aynı sayfadan, Ayarlar → Uygulamalar'dan ya da:

```powershell
& "C:\Program Files\Digital Balance\digitalbalance.exe" uninstall
```

Sınırlar, profiller ve kullanım kaydı da silinir; yeniden kurunca geri gelmez.

## Ekran kararık kaldıysa

1. Ebeveyn parolasını yazın.
2. Olmazsa telefondan süre verin ya da **Devam et**'e basın.
3. Olmazsa yönetici hesabıyla `sc.exe stop DigitalBalance` çalıştırın.
