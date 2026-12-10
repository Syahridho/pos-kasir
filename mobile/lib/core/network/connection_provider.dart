import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_kasir/core/network/connect_client.dart';

enum ConnectionStateStatus { online, offline }

final connectionStatusProvider =
    StateNotifierProvider<ConnectionStatusNotifier, ConnectionStateStatus>((
      ref,
    ) {
      final client = ref.watch(connectClientProvider);
      return ConnectionStatusNotifier(client, Connectivity());
    });

/// Memantau koneksi perangkat + probe `/healthz` dan berhenti saat app di background.
class ConnectionStatusNotifier extends StateNotifier<ConnectionStateStatus>
    with WidgetsBindingObserver {
  ConnectionStatusNotifier(
    this._client,
    this._connectivity, {
    bool autoStart = true,
  }) : super(ConnectionStateStatus.online) {
    if (!autoStart) return;
    WidgetsBinding.instance.addObserver(this);
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final hasTransport = results.any((r) => r != ConnectivityResult.none);
      if (!hasTransport) {
        state = ConnectionStateStatus.offline;
      } else {
        unawaited(checkNow());
      }
    });
    _startTimer();
    unawaited(checkNow());
  }

  final ConnectClient _client;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _timer;
  bool _inBackground = false;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_inBackground) {
        unawaited(checkNow());
      }
    });
  }

  Future<void> checkNow() async {
    try {
      final res = await _client.getWithRetry<dynamic>(
        '/healthz',
        maxAttempts: 2,
      );
      if (mounted) {
        state = res.statusCode == 200
            ? ConnectionStateStatus.online
            : ConnectionStateStatus.offline;
      }
    } catch (_) {
      if (mounted) {
        state = ConnectionStateStatus.offline;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _inBackground = false;
      _startTimer();
      unawaited(checkNow());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _inBackground = true;
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
