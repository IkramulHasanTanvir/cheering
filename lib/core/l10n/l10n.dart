import 'package:flutter/widgets.dart';
import 'package:cheering/core/l10n/generated/app_localizations.dart';

export 'app_exception_text.dart';
export 'generated/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
