# ADR-0002: Sözleşme: iki yönlü satır satır JSON ve kaydedilmiş örnekler

- **Durum:** Kabul
- **Tarih:** 2026-12-28
- **Karar veren:** Kullanıcı (ayrı depo ve eklenti kalıbı); ayrıntılar öneri

## Bağlam
İki programın sürümleri ayrı ayrı değişir. Taşınırken davranışın aynı kaldığı da gösterilmeliydi.

## Karar
[`contract/`](../../contract/README.md): yerel kanalda satır başına bir JSON mesajı. Kumandaların `balance.*` istekleri ve yanıtları uzaktan kontrol 6.4'teki biçimindedir; köprü içeriği çözmeden iletir, eski telefonlar çalışmayı sürdürür. Motor da köprüye istek yollayabilir (`balance.verify`).

`vectors/messages.json` uzaktan kontrol 6.4.3'ün kendi yanıtlarından kaydedildi.

## Değerlendirilen seçenekler
- **Yeni, sade bir biçim:** eşleşmiş eski telefonlar okuyamazdı.
- **gRPC:** iki uçta da yeni kitaplık isterdi.

## Sonuçlar
- Olumlu: davranış farkı testte görünür.
- **Sınır:** alan silmek ya da anlamını değiştirmek sözleşmenin yeni sürümünü ister.
