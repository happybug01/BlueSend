import 'dart:typed_data';

import '../models/device.dart';

abstract class ByteChannel {
  Stream<Uint8List> get input;
  Future<void> add(List<int> data);
  Future<void> flush();
  Future<void> close();
}

abstract class PeerConnection {
  final String peerName;
  PeerConnection(this.peerName);
  ByteChannel get channel;
  Future<void> close();
}

abstract class Transport {
  String get name;
  bool get isSupported;
  Future<bool> ensureReady();
  Future<List<PeerDevice>> discover({Duration timeout = const Duration(seconds: 12)});
  Future<PeerConnection> connect(PeerDevice device);
  Future<void> startServer(ServerCallbacks callbacks);
  Future<void> stopServer();
}

class ServerCallbacks {
  final Future<void> Function(PeerConnection connection) onConnection;
  final void Function(String message) onError;
  ServerCallbacks({required this.onConnection, required this.onError});
}
