import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True while the device has no network connection.
final isOfflineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  yield _isOffline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_isOffline);
}, retry: (retryCount, error) => null);

bool _isOffline(List<ConnectivityResult> results) =>
    results.every((result) => result == ConnectivityResult.none);
