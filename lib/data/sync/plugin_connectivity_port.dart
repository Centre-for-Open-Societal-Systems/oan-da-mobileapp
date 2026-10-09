import 'package:connectivity_plus/connectivity_plus.dart';

import 'connectivity_port.dart';

class PluginConnectivityPort implements ConnectivityPort {
  PluginConnectivityPort(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async {
    try {
      final List<ConnectivityResult> results =
          await _connectivity.checkConnectivity();
      return _isOnline(results);
    } on Object {
      return false;
    }
  }

  @override
  Stream<bool> get onStatusChanged {
    return _connectivity.onConnectivityChanged.map(_isOnline).handleError(
      (Object _, StackTrace _) {},
    );
  }

  static bool _isOnline(List<ConnectivityResult> results) {
    for (final ConnectivityResult result in results) {
      if (result != ConnectivityResult.none) {
        return true;
      }
    }
    return false;
  }
}
