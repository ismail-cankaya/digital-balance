# ADR-0001: Ayrı depo, ayrı motor

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
Dijital denge uzaktan kontrolün içindeydi; her değişiklik bütün uygulamanın yeni sürümünü istiyordu. Güvenlik ağı ayrı depo ve ayrı motorla çalışıyor.

## Karar
`digital-balance`: süre motoru, kurallar, ekranı karartma, telefonun çocuk modu, yönetim ekranları ve sözleşme. `remote-control`: eşleşme, şifreli bağlantı, parola denetimi, denetim günlüğü ve isteği motora ileten köprü. Motor kendi Windows hizmetidir (`DigitalBalance`), kendi veritabanını tutar.

Uzaktan kontrol 6.4.3'teki hâl 1.0.0'dır; tasarım ve davranış taşınırken değişmedi. Eski commit geçmişi uzaktan kontrol deposundadır.

## Değerlendirilen seçenekler
- **Go modülü olarak paylaşmak:** motor yine uzaktan kontrolle birlikte derlenir ve güncellenirdi.
- **Oturum, kanal ve klasör koruma kodunu ortak bir modüle almak:** üç deponun sürümleri birbirine bağlanırdı.

## Sonuçlar
- Olumlu: motor kendi başına güncellenir, hatası uzaktan kontrolü düşürmez.
- **Maliyet:** `internal/session`, `ipc`, `secdir`, `power`, `apps`, `winlist` ve `protocol` uzaktan kontroldekinin kopyasıdır; oradaki bir güvenlik düzeltmesi buraya elle taşınır.
- **Maliyet:** yeni ekran, uygulamanın da yeni sürümünü ister.
