import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/l10n/generated/app_localizations.dart';

/// User-facing text for an [AppException] in the current language.
///
/// Failures the app describes itself (no connection, timeout, expired
/// session, unexpected errors) are translated; messages written by the
/// server for a specific request (validation, conflicts, ...) are shown as
/// the server sent them.
extension AppExceptionText on AppException {
  String localized(AppLocalizations l10n) => switch (this) {
    NetworkException() => l10n.errorNetwork,
    TimeoutException() => l10n.errorTimeout,
    UnauthorizedException() => l10n.errorUnauthorized,
    UnknownException() ||
    CancelledException() ||
    SSLException() => l10n.errorGeneric,
    ServerException(:final statusCode) when (statusCode ?? 500) >= 500 =>
      l10n.errorGeneric,
    _ => message,
  };
}
