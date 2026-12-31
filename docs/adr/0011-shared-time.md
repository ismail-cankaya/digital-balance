# ADR-0011: İki bilgisayarın süresini köprüler bildirir, her motor kendi uygular

- **Durum:** Kabul (1.6.0)
- **Tarih:** 2026-12-31
- **Karar veren:** Kullanıcı (iki bilgisayarda geçen süre tek günlük süreden düşsün); yöntem öneri

## Bağlam
Çocuk iki bilgisayar kullanınca günlük süresi iki kat oluyor. Motor ağı bilmez, yalnız köprüyle konuşur.

## Karar
1. Motor ağa çıkmaz. Köprü, öbür bilgisayarın bildirdiği süreyi `balance.sync` ile verir ve buradaki süreyi alır.
2. Her bilgisayar **yalnız kendi süresini** bildirir. Toplanan süre geri bildirilmez, iki kez sayılmaz.
3. O gün verilen ek süre de bildirilir ve iki tarafta geçer.
4. Günü tutmayan bildirim sayılmaz. Yeni günde herkes sıfırdan başlar.
5. Ortak olan yalnız günlük süredir. Uygulama sınırları, kullanım saatleri ve **Bugün uygulama** bilgisayara özeldir.
6. Gelen süre bellekte durur, geçmişe yazılmaz: haftalık özet o bilgisayarındır.

## Değerlendirilen seçenekler
- **Tek bilgisayar saysın, öbürü sorsun:** o kapalıyken öbüründe süre bilinmezdi.
- **Süreyi kullanım kaydına eklemek:** haftalık özet iki kez sayardı, bağ kalkınca geri alınamazdı.

## Sonuçlar
- **Sınır:** bilgisayarların ağı kesilirse her biri kendi süresini ve öbürünün son bildirdiğini sayar. Ağ gelince toplam düzelir.
- **Sınır:** iki bilgisayar aynı anda kullanılırsa iki süre de sayılır.
