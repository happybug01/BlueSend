import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart' as bts;

import '../core/transport.dart';
import '../models/device.dart';

class _AndroidChannel implements ByteChannel {
  final bts.BluetoothConnection _connection;
  _AndroidChannel(this._connection);

  @override
  Stream<Uint8List> get input => _connection.input;

  @override
  Future<void> add(List<int> data) async {
    _connection.output.add(data);
    await _connection.output.flush();
  }

  @override
  Future<void> flush() => _connection.output.flush();

  @override
  Future<void> close() => _connection.finish();
}

class _AndroidConnection extends PeerConnection {
  final bts.BluetoothConnection _connection;
  _AndroidConnection(super.peerName, this._connection);

  @override
  ByteChannel get channel => _AndroidChannel(_connection);

  @override
  Future<void> close() => _connection.close();
}

class AndroidBluetoothTransport implements Transport {
  bts.BluetoothServerSocket? _server;

  @override
  String get name => 'Android RFCOMM';

  @override
  bool get isSupported => true;

  @override
  Future<bool> ensureReady() async {
    final enabled = await bts.FlutterBluetoothSerial.instance.isEnabled;
    if (enabled != true) {
      await bts.FlutterBluetoothSerial.instance.requestEnable();
    }
    return await bts.FlutterBluetoothSerial.instance.isEnabled ?? false;
  }

  @override
  Future<List<PeerDevice>> discover({Duration timeout = const Duration(seconds: 12)}) async {
    final results = <String, PeerDevice>{};
    for (final device in await bts.FlutterBluetoothSerial.instance.getBondedDevices()) {
      results[device.address] = PeerDevice(
        address: device.address,
        name: device.name ?? device.address,
        rssi: 0,
        bonded: true,
      );
    }
    final subscription = bts.FlutterBluetoothSerial.instance.startDiscovery().listen(
      (result) {
        final device = result.device;
        results[device.address] = PeerDevice(
          address: device.address,
          name: device.name ?? device.address,
          rssi: result.rssi,
        );
      },
    );
    await Future<void>.delayed(timeout);
    await subscription.cancel();
    await bts.FlutterBluetoothSerial.instance.cancelDiscovery();
    return results.values.toList();
  }

  @override
  Future<PeerConnection> connect(PeerDevice device) async {
    final connection = await bts.BluetoothConnection.toAddress(device.address);
    return _AndroidConnection(device.name, connection);
  }

  @override
  Future<void> startServer(ServerCallbacks callbacks) async {
    _server = await bts.BluetoothServerSocket.create();
    _server?.onAccept().listen((connection) {
      callbacks.onConnection(
        _AndroidConnection(connection.remoteAddress, connection),
      );
    });
  }

  @override
  Future<void> stopServer() async {
    await _server?.close();
    _server = null;
  }
}
