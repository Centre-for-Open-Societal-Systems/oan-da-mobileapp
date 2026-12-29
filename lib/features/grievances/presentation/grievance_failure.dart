import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../da/data/da_services.dart';

/// Why a grievance request failed: no connection, an ended session, the
/// registry's own reason, or [fallback] when it gave none.
String grievanceFailure(
  AppLocalizations l10n,
  ApiResult result,
  String fallback,
) {
  if (result.status == ApiStatus.offline) {
    return l10n.grievanceNetworkError;
  }
  if (result.status == ApiStatus.unauthorized) {
    return l10n.grievanceSessionEnded;
  }
  final String message = result.ok ? '' : grievanceFailureText(result);
  return message.isEmpty ? fallback : message;
}
