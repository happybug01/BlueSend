import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../models/transfer.dart';
import 'frame_connection.dart';
import 'protocol.dart';

String _newId() => Random().nextInt(1 << 32).toRadixString(16).padLeft(8, '0');

class IncomingRequest {
  final String id;
  final String fileName;
  final int size;
  final String peerName;
  final Completer<bool> decision;
  IncomingRequest({
    required this.id,
    required this.fileName,
    required this.size,
    required this.peerName,
  }) : decision = Completer<bool>();
}

typedef OnTransferUpdate = void Function(Transfer transfer);

class ReceiveSession {
  final FrameConnection conn;
  final IncomingRequest? Function(Map<String, dynamic> frame) onRequest;
  final OnTransferUpdate onUpdate;
  final bool autoAccept;
  final Future<Directory> Function() resolveDownloadsDir;

  ReceiveSession({
    required this.conn,
    required this.onRequest,
    required this.onUpdate,
    this.autoAccept = false,
    Future<Directory> Function()? downloadsDir,
  }) : resolveDownloadsDir = downloadsDir ?? _defaultDownloadsDir;

  static Future<Directory> _defaultDownloadsDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return Directory('${dir.path}/BlueSend');
  }

  Future<void> run() async {
    final hello = await conn.readFrame();
    if (hello['type'] != 'hello' || hello['app'] != Protocol.appName) {
      await conn.sendFrame(Protocol.error(_newId(), 'not a bluesend peer'));
      return;
    }
    final peerName = (hello['name'] as String?) ?? 'unknown';
    while (true) {
      final frame = await conn.readFrame();
      final type = frame['type'] as String?;
      if (type == 'bye' || type == null) break;
      if (type != 'send') continue;
      final id = frame['id'] as String;
      final fileName = frame['name'] as String;
      final size = (frame['size'] as num).toInt();
      final request = IncomingRequest(id: id, fileName: fileName, size: size, peerName: peerName);
      final accepted = autoAccept || await _decide(request);
      if (!accepted) {
        await conn.sendFrame(Protocol.decline(id));
        _emit(Transfer(
          id: id,
          fileName: fileName,
          size: size,
          direction: TransferDirection.incoming,
          peerName: peerName,
          state: TransferState.declined,
        ));
        continue;
      }
      await conn.sendFrame(Protocol.accept(id));
      final transfer = Transfer(
        id: id,
        fileName: fileName,
        size: size,
        direction: TransferDirection.incoming,
        peerName: peerName,
        state: TransferState.active,
      );
      _emit(transfer);
      try {
        final downloads = await resolveDownloadsDir();
        await downloads.create(recursive: true);
        final safeName = fileName.replaceAll(RegExp(r'[/\\]'), '_');
        final file = File('${downloads.path}/$safeName');
        final sink = file.openWrite();
        var received = 0;
        while (received < size) {
          final remaining = size - received;
          final chunk = await conn.readBlob(remaining > Protocol.frameLimit ? Protocol.frameLimit : remaining);
          sink.add(chunk);
          received += chunk.length;
          transfer.transferred = received;
          _emit(transfer);
        }
        await sink.flush();
        await sink.close();
        final doneFrame = await conn.readFrame();
        transfer.state =
            doneFrame['type'] == 'done' ? TransferState.done : TransferState.failed;
        _emit(transfer);
        await conn.sendFrame(Protocol.ack(id));
      } catch (e) {
        transfer.state = TransferState.failed;
        transfer.error = e.toString();
        _emit(transfer);
        await conn.sendFrame(Protocol.error(id, e.toString()));
      }
    }
  }

  Future<bool> _decide(IncomingRequest request) async {
    final surfaced = onRequest({
      'id': request.id,
      'name': request.fileName,
      'size': request.size,
      'peer': request.peerName,
    });
    if (surfaced == null) return false;
    return await surfaced.decision.future;
  }

  void _emit(Transfer t) => onUpdate(t);
}

class SendSession {
  final FrameConnection conn;
  final String myName;
  final OnTransferUpdate onUpdate;
  SendSession({required this.conn, required this.myName, required this.onUpdate});

  Future<void> run(List<File> files) async {
    await conn.sendFrame(Protocol.hello(deviceName: myName, platform: Platform.operatingSystem));
    for (final file in files) {
      final id = _newId();
      final size = await file.length();
      final transfer = Transfer(
        id: id,
        fileName: file.uri.pathSegments.last,
        size: size,
        direction: TransferDirection.outgoing,
        peerName: 'peer',
        state: TransferState.waiting,
      );
      onUpdate(transfer);
      await conn.sendFrame(Protocol.sendRequest(
        id: id,
        fileName: transfer.fileName,
        size: size,
        mime: 'application/octet-stream',
      ));
      final reply = await conn.readFrame();
      if (reply['type'] != 'accept') {
        transfer.state = TransferState.declined;
        onUpdate(transfer);
        continue;
      }
      transfer.state = TransferState.active;
      onUpdate(transfer);
      try {
        await for (final chunk in file.openRead()) {
          await conn.sendBlob(Uint8List.fromList(chunk));
          transfer.transferred += chunk.length;
          onUpdate(transfer);
        }
        await conn.sendFrame(Protocol.done(id));
        final ack = await conn.readFrame();
        transfer.state = ack['type'] == 'ack' ? TransferState.done : TransferState.failed;
        onUpdate(transfer);
      } catch (e) {
        transfer.state = TransferState.failed;
        transfer.error = e.toString();
        onUpdate(transfer);
        return;
      }
    }
    await conn.sendFrame({'type': 'bye'});
  }
}
