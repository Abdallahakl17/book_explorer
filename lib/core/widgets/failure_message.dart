import '../error/failures.dart';
import '../localization/l10n/app_localizations.dart';

/// Maps a [Failure] to a localized message. Failures carry an English
/// developer message; the UI never shows that one.
String failureMessage(AppLocalizations l10n, Failure? failure) {
  return switch (failure) {
    NetworkFailure() => l10n.errorNetwork,
    TimeoutFailure() => l10n.errorTimeout,
    ServerFailure() => l10n.errorServer,
    NotFoundFailure() => l10n.errorNotFound,
    InvalidQueryFailure() => l10n.errorInvalidQuery,
    CacheFailure() => l10n.errorCache,
    ParseFailure() => l10n.errorParse,
    UnexpectedFailure() => l10n.errorUnexpected,
    null => l10n.errorUnexpected,
  };
}
