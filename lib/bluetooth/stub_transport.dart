import 'dart:async';

import '../core/transport.dart';
import '../models/device.dart';

class UnsupportedTransport implements Transport {
  final String platform;
  UnsupportedTransport(this.platform);

  @override
  String get name => 'unsupported on $platform';

  @override
  bool get isSupported => false;

  @override
  Future<bool> ensureReady() async => false;

  @override
  Future<List<PeerDevice>> discover({Duration timeout = const Duration(seconds: 12)}) async {
    throw UnsupportedError(
        'Le transport Bluetooth RFCOMM nest pas encore disponible sur $platform. Voir README.');
  }

  @override
  Future<PeerConnection> connect(PeerDevice device) => throw UnsupportedError('non supporte');

  @override
  Future<void> startServer(ServerCallbacks callbacks) => throw UnsupportedError('non supporte');

  @override
  Future<void> stopServer() async {}
}
