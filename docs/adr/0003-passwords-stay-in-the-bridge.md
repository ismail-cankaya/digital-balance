# ADR-0003: Parola ve onay anahtarı köprüde kalır

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Ebeveyn parolasını Güvenlik ağı da kullanır; yanlış denemeler Yönetici Modu ile aynı sayaçta sayılır.

## Karar
Parola, onay anahtarları ve deneme sayacı uzaktan kontroldedir. Köprü işlemden önce doğrular ve motora yalnız sonucu (`admin`, `proof`) bildirir. Kararan ekranda yazılan parolayı motor `balance.verify` ile köprüye sorar, saklamaz ve günlüğe yazmaz.

## Değerlendirilen seçenekler
- **Parolayı motora taşımak:** motor kurulu değilken Güvenlik ağı parolasız kalırdı; deneme sayacı ikiye bölünürdü.

## Sonuçlar
- Olumlu: geçişte parola yerinden oynamaz.
- **Sınır:** köprü yokken kararan ekran parolayla açılamaz; bkz. [ADR-0004](0004-bridge-loss.md).
