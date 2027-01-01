# Dijital denge

Bir bilgisayarda hesap, çocuk ve uygulama başına kullanım süresini sayar ve sınırları uygular. Telefonda çocuk modunu verir. [Uzaktan kontrol](https://github.com/ismail-cankaya/remote-control) uygulamasının eklentisidir: eşleşmeyi, şifreli bağlantıyı ve parola denetimini o sağlar.

**[Kullanım kılavuzu](docs/user-guide.md)**

> 1.9.0 ekran kararmışken bilgisayarı kapatmadan önce şifre sorabilir; motor değişti. 1.8.0 kullanım saatlerini tek sayfada gün gün düzenletir ve bir günü tamamen kapatır; motor değişti. 1.7.0 tarayıcıdaki oyun ve siteleri de sayar; motor değişti. 1.6.0 iki bilgisayarda geçen süreyi tek günlük süreden düşer; motor değişti. 1.5.0 telefona günlük süre ve kullanım saati koydurur; motor değişmedi. 1.4.0 bilgisayarı kişi seçerek verdirir; motor değişmedi. 1.3.0 **Denetlediklerim** listesini getirir ve sınırı olan bir Windows hesabını, kuralları ve süresiyle tek işlemde kişiye geçirir; motor değişti. 1.2.2 bütün yazıları kısaltır; motorun beş uyarısı da değişti, onlar 1.3.0 motoruyla gelir. 1.2.1 pencerelere kısa bir geçiş ekler; motor değişmedi. 1.2.0 kişi sayfasını kısaltır ve kendi hesabınızı başkasına tek dokunuşla verdirir; motor değişmedi. 1.1.1 süre, saat ve tarihi silindirle seçtirir; motor değişmedi. 1.1.0 ekranları yeniler ([eski yer, yeni yer](docs/screens-1.1.md)) ve bir güne kadar her dakika ek süre verir. 1.0.0, uzaktan kontrol 6.4.3'teki hâlin ayrı depoya taşınmışıdır; tasarım ve davranış değişmedi. Gerçek cihazda henüz denenmedi: [elle denenecekler](docs/manual-tests.md).

## Depoda ne var

| Yer | İçerik |
|---|---|
| [`contract/`](contract/README.md) | Uzaktan kontrol ile motor arasındaki `balance.*` sözleşmesi ve iki tarafın da sınandığı örnekler |
| `internal/balance` | Süre motoru: sayaç, kurallar, saatler, profiller, görevler, molalar, haftalık özet |
| `internal/api` | Sözleşmenin motor tarafı |
| `internal/win`, `cmd/digitalbalance` | Windows hizmeti, ekran karartma, [kurma ve kaldırma](docs/windows-setup.md) |
| `cmd/digitalbalance-testengine` | Bilgisayara dokunmayan deneme motoru |
| `packages/digital_balance_ui` | Yönetim ekranları (Flutter) |
| `packages/digital_balance_phone` | Telefonun çocuk modu ve günlük süresi (Android) |
| `VERSION`, `scripts/release.sh` | Sürüm numarası ve yayın dosyası |
| [`docs/`](docs/code-overview.md) | Kod açıklaması, [kararlar](docs/adr/README.md), elle denenecekler |

## Sınama

```sh
sh scripts/test.sh
```

Çocuk modunun Kotlin testleri uzaktan kontrolün Gradle'ıyla koşar (`mobile-app/android` içinde): `./gradlew :digital_balance_phone:testDebugUnitTest`

Yayın dosyası: `sh scripts/release.sh` → `dist/` ([yayımlama](docs/release.md))

Kullanılan kitaplıklar: [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)

## Kurallar

- Her sürüm kendi dalında. `test` ve `main` depo sahibinin onayını ister.
- Her karar için bir [ADR](docs/adr/README.md). Bir özellik ancak yapılınca arayüzde görünür.
- İmza anahtarı, parola, kişisel bilgi ve bir bilgisayarın kuralları depoya girmez.
