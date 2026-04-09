import 'package:flutter/widgets.dart';
import 'package:infinite_list_rl_example/l10n/gen/app_localizations.dart';

export 'package:infinite_list_rl_example/l10n/gen/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
