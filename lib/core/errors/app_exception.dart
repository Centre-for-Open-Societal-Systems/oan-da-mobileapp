/// Failure that screens can show without reading a database or plugin error.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageException extends AppException {
  const StorageException(super.message);
}
