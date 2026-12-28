import '../../../core/network/api_result.dart';

const Set<String> _fixedRegistryMessages = <String>{
  'Registry is not configured.',
  'Registry access is not there. Contact Admin.',
  'Registry could not complete the request.',
  'Registry is unavailable. Try again shortly.',
};

/// Explains why a registry intake request failed.
///
/// The backend's own `message` is shown as it is. Older fixed messages, and
/// responses without a message, get clearer wording for their status.
String describeRegistryIntakeError(ApiResult result) {
  final int status = result.statusCode;
  if (status == 401 || result.status == ApiStatus.unauthorized) {
    return 'Your session has ended. Please sign in again.';
  }
  final Map<String, Object?> body = result.json ?? const <String, Object?>{};
  final Object? details = body['details'];
  final Map<Object?, Object?> detailMap = details is Map
      ? details
      : const <Object?, Object?>{};
  final Object? sent = body['message'];
  final String message = (sent is String ? sent : result.message ?? '').trim();
  final bool unexplained =
      sent is! String &&
      !detailMap.values.any(
        (Object? value) => value is String && value.trim().isNotEmpty,
      ) &&
      const <int>{403, 500, 502, 503, 504}.contains(status);
  if (status != 0 &&
      message.isNotEmpty &&
      !unexplained &&
      !_fixedRegistryMessages.contains(message)) {
    return message;
  }
  final Object? reason = detailMap['registry_message'];
  final String registryMessage = reason is String ? reason.trim() : '';
  return switch (status) {
    0 =>
      message.isNotEmpty
          ? message
          : 'Could not reach the server. Check your connection and try again.',
    403 =>
      'You do not have access to this registry. '
          'Please contact your administrator.',
    500 => 'This survey is not set up yet. Please contact your administrator.',
    502 =>
      registryMessage.isNotEmpty
          ? 'The registry did not accept the survey: $registryMessage'
          : 'The registry could not complete the request and did not say why. '
                'Please try again; if it keeps failing, contact support.',
    503 || 504 =>
      'The registry could not be reached. Please try again in a few minutes.',
    _ =>
      message.isNotEmpty ? message : 'Something went wrong. Please try again.',
  };
}

/// A failed intake step. A null [step] means sending for approval failed.
class IntakeSubmitError implements Exception {
  IntakeSubmitError(this.error, {required this.step, required this.saved})
    : message = describeRegistryIntakeError(error);

  final ApiResult error;
  final String? step;
  final int saved;
  final String message;

  @override
  String toString() => message;
}

/// Banner text for a survey that could not be submitted.
String describeIntakeSubmitError(IntakeSubmitError error) {
  final String reason = error.message.endsWith('.')
      ? error.message
      : '${error.message}.';
  final String? step = error.step;
  if (step == null) {
    return 'Every step was saved, but the survey was not sent for approval. '
        '$reason Your saved steps are kept: submit again to retry.';
  }
  final String kept = switch (error.saved) {
    0 => '',
    1 => ' The step saved before it is kept and will not be sent again.',
    final int count =>
      ' The $count steps saved before it are kept and will not be sent again.',
  };
  return '"$step" was not saved. $reason$kept';
}
