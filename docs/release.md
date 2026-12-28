# Yayımlama

Uygulamadaki **Kur** düğmesi dosyayı GitHub sürüm sayfasından indirir. Yayımlanmamış sürüm kurulamaz.

1. Yayımlanacak commit'te `VERSION` ile `packages/*/pubspec.yaml` aynı sürümü yazmalı.
2. Dosyayı derleyin (Go; Windows'ta Git Bash):

   ```sh
   sh scripts/release.sh
   ```

3. `dist/SHA256SUMS` içindeki özet, uzaktan kontroldeki `windows-agent/internal/driversetup/balance.go` içindekiyle aynı olmalı. Değilse yayımlamayın: ya commit ya Go sürümü farklıdır.
4. GitHub'da **Releases → Draft a new release**: etiket `v<VERSION>`, hedef bu commit. `dist/` içindeki iki dosyayı ekleyin; adlarını değiştirmeyin.
5. Yayımladıktan sonra bir bilgisayarda **Kur**'u deneyin.

Yayımlanan bir sürümün dosyası değiştirilmez; düzeltme yeni sürümle çıkar.
