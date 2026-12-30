# 1.1 ekranları: eski yer, yeni yer

1.0'da bir hesabın bütün ayarları tek uzun kutudaydı. 1.1'de sıra **cihaz → kişi → başlık**tır. Telefonda
kişi ve başlıkları ayrı sayfadır; genişliği en az 720 olan yerde solda kişiler, sağda sekmeler durur.
Bir satırın görünme koşulu 1.0'dakiyle aynıdır.

**1.2'de** telefonda kişi sayfası kısaldı: kalan süre, **15 dk ver**, **Şimdi kilitle** (eski "Ara ver") ve
Günlük süre, Kullanım saatleri, Süre dolunca, Uygulamalar satırları. Süre ve saatler, Görevler, Profil ve
haftalık grafik **Kişi → Diğer ayarlar**'dadır. Geniş ekranda sekmeler aynıdır. "Şimdi çocuk kullanıyor"un
yeni adı **Kardeşime verdim**. Aşağıdaki tablo 1.0 ile 1.1 arasıdır.

| 1.0'daki yeri | 1.1'deki yeri | Kod |
|---|---|---|
| Cihazın sayfa başlığı | Üst çubuk (uygulama çizer); telefonda yanında kişi | `BalanceView.bar` |
| Hesap: bugün kullanılan, şu an geçerli, şu an ekranda | Kişi → Özet | `person_page.dart` `_today` |
| Hesap: süre ver, ara ver, devam et (telefondan) | Kişi → Özet | `quick.dart` `QuickButtons` |
| Hesap: ek süre isteği, uygulama isteği, biten görev | Herkes ve Kişi → Özet | `requests.dart` |
| Hesap: şimdi çocuk kullanıyor | Kişi → Özet | `_summary` |
| Hesap: bilgisayarın saati geri alınmış | Kişi → Özet | `_summary` |
| Hesap: haftalık özet | Kişi → Özet → Haftalık ayrıntılar | `week_page.dart` |
| Hesap: günlük sınır, günlere göre süre, süre dolunca, uygulanmayan günler | Kişi → Süre ve saatler | `_time` |
| Hesap: bugün uygulama, sınırı kaldır, ek süre iste (bu bilgisayarda) | Kişi → Süre ve saatler | `_time` |
| Hesap: kullanım saatleri, ödev saati, mola ve göz dinlendirme | Kişi → Süre ve saatler | `_time` |
| Hesap: uygulama ve kategori sınırı, bugün kullanılanlar | Kişi → Uygulamalar | `_apps` |
| Hesap: sınıra sayılmayan uygulama | Kişi → Uygulamalar | `_apps` |
| İzinli ve engelli uygulamalar sayfası | Kişi → Uygulamalar | `app_rules.dart` |
| Görevler sayfası | Kişi → Görevler | `tasks.dart` |
| Hesap: çocuğun adı ve yaşı, yaşa göre öneri, profili sil | Kişi → Profil | `_profilePage` |
| Hesap: ortak hesap, yalnız çocukta say, hesabı kullanan çocuk | Kişi → Profil | `_profilePage` |
| Çocuk ekle | Kişiler listesi | `kids.dart` `KidAddRow` |
| Ebeveyn parolası | Genel ayarlar; motor çalışmıyorken doğrudan sayfada | `general_page.dart` |
| Koruma, Uygulama kategorileri, Tatiller | Genel ayarlar | `general_page.dart` |
| Öteki hesaplar (Yönetici Modu kapalıyken) | Genel ayarlar | `general_page.dart` |
| Parmak iziyle onayla | Genel ayarlar | `quick.dart` `QuickApproveGroup` |
| Motoru kur, güncelle | Motor kurulu değilken sayfanın kendisi; kuruluyken Genel ayarlar | `setup.dart` |
| Motoru kaldır, sayacın açıklaması | Genel ayarlar | `general_page.dart` |
| Ek süre isteği bildirimi önerisi, Sürem ve kurallarım | Herkes | `balance_page.dart` `_everyone` |

**Yeni:** son yedi günün grafiği, bugün en çok kullanılanlar, bugün kazanılan süre, 2 saat ve özel süre,
her değişiklikten sonra "Cihaz, Kişi: ne yapıldı" iletisi.

**Sınırlar**

- Ek süre yalnız o gün geçerlidir; özel sürede en çok 1 gün seçilir. 1.0 motoru yalnız 15, 30 ve 60 dakika
  kabul eder; onunla 2 saat ve özel süre görünmez (`giveMax`).
- Süre ver ve ara ver yalnız uzaktan yapılır; bilgisayarın kendi sayfasında yoktur (1.0'da da yoktu).
