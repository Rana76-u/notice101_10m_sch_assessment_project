import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class ConnectivityProbe {
  Future<bool> check();
}

class DeviceConnectivityProbe implements ConnectivityProbe {
  DeviceConnectivityProbe([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> check() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}
