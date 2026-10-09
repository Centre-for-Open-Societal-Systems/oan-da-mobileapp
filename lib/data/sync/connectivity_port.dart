/// Narrow connectivity view so the worker can be tested without a plugin.
abstract class ConnectivityPort {
  Future<bool> get isOnline;
  Stream<bool> get onStatusChanged;
}
