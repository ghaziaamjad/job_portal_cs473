import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectionStatusController =
      StreamController<bool>.broadcast();

  Stream<bool> get connectionStatus => _connectionStatusController.stream;
  bool _isConnected = true;
  bool get isConnected => _isConnected;

  ConnectivityService() {
    _init();
  }

  Future<void> _init() async {
    final result = await _connectivity.checkConnectivity();
    _isConnected = _isConnectedFromResult(result);
    _connectionStatusController.add(_isConnected);

    _connectivity.onConnectivityChanged.listen((result) {
      final connected = _isConnectedFromResult(result);
      if (connected != _isConnected) {
        _isConnected = connected;
        _connectionStatusController.add(_isConnected);
      }
    });
  }

  bool _isConnectedFromResult(ConnectivityResult result) {
    return result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet;
  }

  Future<bool> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _isConnected = _isConnectedFromResult(result);
    return _isConnected;
  }

  void dispose() {
    _connectionStatusController.close();
  }
}