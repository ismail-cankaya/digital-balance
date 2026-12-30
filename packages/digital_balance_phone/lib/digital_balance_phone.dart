/// Telefonun çocuk modunun Android tarafı.
library;

import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:flutter/services.dart';

/// `ChildModePlugin.kt` ile konuşur.
class PhoneChildMode implements ChildModeControl {
  const PhoneChildMode();
  static const _m = MethodChannel('digital_balance/child_mode');

  @override
  Future<ChildModeSettings> get() async {
    final m = (await _m.invokeMapMethod<String, Object?>('get'))!;
    return ChildModeSettings(
      apps: {...(m['apps']! as List<Object?>).cast<String>()},
      minutes: m['minutes']! as int,
      biometric: m['biometric']! as bool,
      password: m['password']! as bool,
      finger: m['finger']! as bool,
      access: m['access']! as bool,
      remote: m['remote']! as bool,
      limited: m['limited']! as bool,
    );
  }

  @override
  Future<void> set({
    required Set<String> apps,
    required int minutes,
    required bool biometric,
  }) => _m.invokeMethod<void>('set', {
    'apps': [...apps],
    'minutes': minutes,
    'biometric': biometric,
  });

  @override
  Future<String?> setPassword(String p, {String? old}) =>
      _m.invokeMethod<String>('password', {'password': p, 'old': old});

  @override
  Future<String?> setRemote(bool on, {String? password}) =>
      _m.invokeMethod<String>('remote', {'on': on, 'password': password});

  @override
  Future<String?> start() => _m.invokeMethod<String>('start');
}
