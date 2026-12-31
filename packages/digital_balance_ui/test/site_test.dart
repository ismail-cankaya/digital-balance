import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('yazılan ya da yapıştırılan adres site olur', () {
    for (final (text, want) in [
      ('poki.com', 'site:poki.com'),
      (' https://www.YouTube.com/watch?v=1 ', 'site:youtube.com'),
      ('oyun.example.com:8080/a', 'site:oyun.example.com'),
      ('youtube', null),
      ('oyun oyna.com', null),
      ('', null),
      ('192.168.1.1', null),
    ]) {
      expect(balanceSite(text)?.id, want, reason: text);
    }
    expect(BalanceList(const []).sites, isFalse);
  });
}
