# ADR-0009: Hesap kişiye tek işlemde geçer

- **Durum:** Kabul (1.3.0)
- **Tarih:** 2026-12-30
- **Karar veren:** Kullanıcı ([uzaktan kontrol ADR-0101](https://github.com/ismail-cankaya/remote-control/blob/feature/7.0.0-supervised-people/docs/adr/0101-supervised-people.md)); ayrıntılar öneri

## Bağlam
Sınırı olan bir Windows hesabı kişiye bağlanınca kurallarını uygulama tek tek kopyalıyordu. O günkü süre kayboluyor, yarıda kalan iş kuralların bir kısmını eksik bırakıyordu.

## Karar
1. `balance.adopt` hesabın sınırlarını, bugünkü ve ek süresini, görevlerini, izinli uygulamalarını ve kaydını kişiye tek veritabanı işleminde geçirir. Yeni hâl aynı işlemin içinden okunur: bellek ile kayıt ayrışamaz.
2. İkisinde de olan sınırda kişininki kalır. Süreler toplanır. Kilit ve uyku karartma olur.
3. Hesabın saati geri alınmışsa sayılan gün de geçer: taşımak yeni süre kazandırmaz.
4. Kişi silinince kendi hesabında, bağlanmadan önceki sınırlar da kalkar. Ortak hesabın sınırları sahibinindir, kalır.
5. Uygulama komutu yalnız yanıtta `adopt: true` varsa kullanır. Eski motorda sınırı olan hesap bağlanmaz.

## Sonuçlar
- **Sınır:** kişinin iki bilgisayardaki süresi toplanmaz.
