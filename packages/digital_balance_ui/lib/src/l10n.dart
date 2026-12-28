import 'package:flutter/widgets.dart';

import 'l10n/balance_localizations.dart';
import 'l10n/balance_localizations_en.dart';
import 'l10n/balance_localizations_tr.dart';

export 'l10n/balance_localizations.dart' show BalanceLocalizations;

final _tr = BalanceLocalizationsTr(), _en = BalanceLocalizationsEn();

/// Uygulamanın dilindeki metinler; bilinmeyen dilde Türkçe. Uygulamanın çeviri listesine bir şey
/// eklemesi gerekmez.
BalanceLocalizations balanceL10n(BuildContext context) =>
    balanceL10nOf(Localizations.localeOf(context).languageCode);

BalanceLocalizations balanceL10nOf(String languageCode) =>
    languageCode == 'en' ? _en : _tr;
