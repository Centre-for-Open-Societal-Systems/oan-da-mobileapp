import 'app_exception.dart';

/// Success value or an [AppException]. Callers branch on [error].
class Result<T> {
  const Result.ok(this.value) : error = null;

  const Result.err(this.error) : value = null;

  final T? value;
  final AppException? error;

  bool get isOk => error == null;
}
