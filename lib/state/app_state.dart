import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../bluetooth/transport_registry.dart';
import '../core/frame_connection.dart';
import '../core/session.dart';
import '../core/transport.dart';
import '../models/device.dart';
import '../models/transfer.dart';

class AppState extends ChangeNotifier {
  final Transport transport = createTransport();

  final List<PeerDevice> devices = [];
  final List<Transfer> transfers = [];
  final Map<String, IncomingRequest> pendingRequests = {};

  bool serverRunning = false;
  bool discovering = false;
  bool autoAccept = false;
  String? statusMessage;

  String get deviceName =>
      Platform.localHostname.isEmpty ? 'BlueSend' : Platform.localHostname;

  set autoAcceptOn(bool value) {
    autoAccept = value;
    notifyListeners();
  }

  void _notify() => notifyListeners();

  Future<void> startServer() async {
    if (!await transport.ensureReady()) {
      statusMessage = 'Bluetooth indisponible';
      _notify();
      return;
    }
    try {
      await transport.startServer(ServerCallbacks(
        onConnection: _handleIncoming,
        onError: (m) {
          statusMessage = m;
          _notify();
        },
      ));
      serverRunning = true;
      statusMessage = null;
    } catch (e) {
      statusMessage = e.toString();
    }
    _notify();
  }

  Future<void> stopServer() async {
    await transport.stopServer();
    serverRunning = false;
    _notify();
  }

  Future<void> refreshDevices() async {
    discovering = true;
    _notify();
    try {
      devices
        ..clear()
        ..addAll(await transport.discover());
      statusMessage = null;
    } catch (e) {
      statusMessage = e.toString();
    } finally {
      discovering = false;
      _notify();
    }
  }

  Future<void> sendFiles(PeerDevice device, List<File> files) async {
    if (!await transport.ensureReady()) {
      statusMessage = 'Bluetooth indisponible';
      _notify();
      return;
    }
    try {
      final conn = await transport.connect(device);
      final frameConn = FrameConnection(conn.channel);
      final session = SendSession(
        conn: frameConn,
        myName: deviceName,
        onUpdate: upsertTransfer,
      );
      await session.run(files);
      await conn.close();
      statusMessage = null;
    } catch (e) {
      statusMessage = e.toString();
    }
    _notify();
  }

  Future<void> _handleIncoming(PeerConnection connection) async {
    final frameConn = FrameConnection(connection.channel);
    final session = ReceiveSession(
      conn: frameConn,
      autoAccept: autoAccept,
      onRequest: (frame) {
        final request = IncomingRequest(
          id: frame['id'] as String,
          fileName: frame['name'] as String,
          size: frame['size'] as int,
          peerName: frame['peer'] as String,
        );
        pendingRequests[request.id] = request;
        _notify();
        return request;
      },
      onUpdate: upsertTransfer,
    );
    try {
      await session.run();
    } catch (e) {
      statusMessage = e.toString();
    } finally {
      pendingRequests.clear();
      await connection.close();
      _notify();
    }
  }

  void decideRequest(String id, bool accept) {
    final request = pendingRequests.remove(id);
    if (request != null && !request.decision.isCompleted) {
      request.decision.complete(accept);
    }
    _notify();
  }

  void upsertTransfer(Transfer transfer) {
    final existing = transfers.where((t) => t.id == transfer.id).firstOrNull;
    if (existing == null) {
      transfers.insert(0, transfer);
    } else {
      existing
        ..state = transfer.state
        ..transferred = transfer.transferred
        ..error = transfer.error;
    }
    notifyListeners();
  }
}
