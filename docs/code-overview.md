# Kod açıklaması

## Özet

Windows hizmeti (`digitalbalance.exe run`, SYSTEM) süreleri sayar ve sınırları uygular. Aynı dosya, hizmetin başlattığı iki süreç daha olur: kullanıcının oturumundaki yardımcı (`session`) ve ekranı karartan süreç (`shade`). Uzaktan kontrolün servisi yerel kanaldan bağlanır (köprü).

Bir isteğin yolu: telefon → uzaktan kontrol (şifre, yetki) → `win` kanalı → `api` → `balance` → `db`. Bir sınırın yolu: `balance` her saniye oturumdaki yardımcıya dokunma ve öndeki uygulamayı sorar, süre dolunca `shade`, kilit ya da uyku ister.

Sınama: `sh scripts/test.sh`. Derleme: `sh scripts/release.sh`.

## Ayrıntı

| Yer | Sorumluluğu |
|---|---|
| `contract` | Zarf, metot ve hata adları, `vectors/messages.json` |
| `internal/api` | İstekleri yanıtlar, yetkiye ayrıca bakar, olayları sıraya koyar; köprü iki dakika yoksa sayacı durdurur |
| `internal/balance` | `engine.go` sayaç ve kararlar; `store.go` şema; `schedule.go` saatler ve öncelik; `kid.go` profiller; `adopt.go` hesabı kişiye geçirme; `gate.go`, `newapp.go` izinli uygulamalar; `category.go`, `homework.go`, `breaks.go`, `tasks.go`, `week.go`, `holiday.go`; `guard.go` açık kapılar; `quick.go` ara ver ve süre ver; `import.go` eski verinin taşınması; `fake.go` deneme motorunun sahte Windows'u |
| `internal/win` | Hizmet, kurma ve kaldırma, yerel kanal |
| `internal/helper`, `internal/shade` | Oturumdaki yardımcı; uyarı pencereleri ve karartma ekranı |
| `internal/session`, `ipc`, `protocol` | Yardımcı süreçleri başlatma ve onlarla konuşma |
| `internal/seal` | Windows'un kapatma ayarlarını geçici değiştirme |
| `internal/apps`, `winlist` | Uygulamayı tanıma |
| `internal/power`, `secdir`, `db`, `lang`, `logging`, `authz` | Uyku; klasör izinleri; SQLite; ekrandaki dil; günlük; parola yanıtları |
| `packages/digital_balance_ui` | `model.dart` yanıtlar ve istekler; `host.dart` uygulamadan istenenler; `setup.dart` kurma kartı; `state.dart` riverpod; `screens/`: `balance_page.dart` Herkes ve kişi listesi, `person_page.dart` kişinin başlıkları, `general_page.dart` genel ayarlar, `requests.dart` istekler, `give_time.dart` süre penceresi, `week_chart.dart` grafik, `frame.dart` ortak sayfa ve değişiklik iletisi; `wheel.dart` silindirle süre, saat ve tarih seçimi |
| `packages/digital_balance_phone` | `ChildMode` kararlar (Android'siz, sınanır); `ChildModeHost` erişilebilirlik olayları; `ChildCover` örtü; `ExitActivity` parmak iziyle çıkış; `ChildModeApp` uygulamadan istenenler |

`model.dart` içindeki "5.6.10 öncesi bilgisayar" gibi sürümler uzaktan kontrolündür: telefon, motoru kendi içinde taşıyan eski bilgisayarları da yönetir.

Bilinen sınırlar: Windows yöneticisi olan kişi hizmeti durdurabilir. `session`, `ipc`, `secdir`, `power`, `apps`, `winlist` ve `protocol` uzaktan kontroldekinin kopyasıdır ([ADR-0001](adr/0001-separate-repository.md)).

## Değişiklik geçmişi

| Sürüm | Değişiklik |
|---|---|
| 1.9.0 | Kapatma şifresi: `internal/balance/shutdown.go` ayar ve `Shade.Power`, `shadePad.askPower` ekrandaki adım, `WindowsShade.act` işi yapar. `ShadeInput.Action` doluysa parola ekranı açmaz ([ADR-0015](adr/0015-password-for-shutdown.md)). `internal/seal` Windows'un kapatma yollarını karartma boyunca kapatır, eski değerleri `sealed.json`'dan geri koyar; `Engine.sealing` ne zaman olacağını seçer ([ADR-0016](adr/0016-windows-shutdown-paths.md)) |
| 1.8.0 | Kullanım saatleri sayfası (`screens/hours_page.dart`): haftanın çubukları, gün sayfası, kopyalama. `WeekHours` (`week_hours.dart`) aralıkları güne göre tutar, birleştirir ve kaydederken aynı saatleri tek satırda toplar. Kapalı gün motorda `ClosedOn` işaretli bir `Window`'dur, en çok aralık 60 ([ADR-0013](adr/0013-closed-days.md)). Ödev saati ve telefon da aynı sayfayı kullanır; telefonda `PhoneLimit.Rule.open` günün saatine bakar, eski tek aralık okunurken bütün günlere geçer ([ADR-0014](adr/0014-phone-hours-per-day.md)) |
| 1.1.1 | Süre, saat ve tarih silindirle seçilir (`wheel.dart`); `ChoiceButtons` yazılar sığmayınca liste olur, kelime bölünmez. Motor değişmedi |
| 1.2.0 | Kişi sayfası: kalan süre, 15 dk ver, Şimdi kilitle ve dört ayar; kalanı **Diğer ayarlar**'da (`PersonSection.more`). "Bu hesabı kardeşim de kullanıyor" ve "Kardeşime verdim" (`lend.dart`) var olan ortak hesap, `childOnly` ve profil çağrılarını sırayla yapar. `BalanceView.top` ilk sayfanın üstüne cihaz seçimi koyar. Motor değişmedi |
| 1.2.1 | Pencereler `showBalanceDialog` (`motion.dart`) ile açılır: telefonda alttan, geniş ekranda ortadan, 0,2 sn. Motor değişmedi |
| 1.2.2 | Yazılar kısaldı: açıklama en çok iki kısa cümle, noktalı virgül, uzun çizgi ve parantez yok. `categoryNavHint`, `balanceHoursHint`, `breaksHint` ve `earnedHint` kaldırıldı. Motorda yalnız süre uyarılarının noktalaması değişti (`internal/helper/balance.go`) |
| 1.3.0 | **Denetlediklerim**: kişi listesi, ekleme penceresinde yaşa göre süre ve Windows hesabı. `balance.adopt`: hesabın sınırları, süresi, görevleri ve kaydı tek işlemde kişiye geçer; yeni hâl aynı işlemin içinden okunur. Profil silinince kişinin kendi hesabındaki eski sınırlar da silinir. `copyBalanceRules` kaldırıldı, kişiye özel sözler genelleşti |
| 1.4.0 | Kişi seçerek verme: `LendCard` ilk sayfanın en üstünde (`balanceLender`), `giveAccount` ilk verişi de kurar. `balanceTrayPeople`: tepsideki kişiler. Motor değişmedi |
| 1.7.0 | Tarayıcı siteleri: yardımcı öndeki tarayıcının adres çubuğunu okur (`internal/helper/site*.go`, UI Automation). `siteIn` bilinen ya da seçilen siteyi `site:<ad>` uygulamasına çevirir (`internal/balance/site.go`), tarayıcının sınırı onu da sayar (`in:` süreleri). Karartmada **Sekmeyi kapat**. Gerçek tarayıcı testi: `DIGITAL_BALANCE_BROWSER=<.exe yolu> go test ./internal/helper -run TestBrowser`, pencere ayrı masaüstünde açılır |
| 1.6.0 | Ortak süre: köprü `balance.sync` ile öbür bilgisayarların süresini verir (`internal/balance/peers.go`), `usedFor` ve `Rule.more` onu günlük sınıra katar. Bellekte durur, geçmişe ve haftalık özete yazılmaz. Ekran: `SharedTimeGroup`, `copyLimitToShared`. Sahte bilgisayarın saati öğlenden başlar: örnek testi gece düşüyordu |
| 1.5.0 | Telefonda günlük süre: `PhoneLimit` (saf Kotlin), `FrontWindow` (çocuk moduyla ortak pencere kararı), `ChildCover` artık `CoverFace` gösterir, `PhoneLimitRemote` uygulamanın çağırdığı yerdir. Ekran: `PhoneLimitView`, durum `phoneLimitProvider`. Çocuk modu parolası, süre konmuşken eskisi yazılmadan değişmez. Motor değişmedi |
| 1.1.0 | Ekranlar cihaz → kişi → başlık düzeninde ([yer tablosu](screens-1.1.md)); ek süre bir güne kadar her dakika (`giveMax`) |
| 1.0.0 | Uzaktan kontrol 6.4.3'ten ayrıldı |
