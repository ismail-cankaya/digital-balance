# ADR-0007: Telefonun çocuk modu bir Flutter eklentisidir

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Çocuk modu, telefonda uzaktan kontrolün erişilebilirlik hizmetiyle çalışır. Android'de her uygulamanın izni ayrıdır.

## Karar
Kod `packages/digital_balance_phone` içindedir ve uygulamanın içine derlenir; ayrı APK yoktur. Uygulamadan `ChildModeApp` arayüzüyle dört şey ister: erişilebilirlik hizmeti, veri klasörü, parola kasası, dil. Uygulama sınıfın adını manifestte `io.digitalbalance.phone.APP` ile bildirir; böylece mod Flutter açılmadan, hizmetten de başlar.

Veri dosyası (`child-mode.json`) ve parola kasası aynı yerde ve biçimdedir.

## Değerlendirilen seçenekler
- **Ayrı APK:** ikinci bir erişilebilirlik izni ve yeniden kurulum isterdi.

## Sonuçlar
- Olumlu: güncelleyince ayarlar ve parola kalır.
- **Sınır:** çocuk modundaki değişiklik uygulamanın yeni sürümüyle gelir.
