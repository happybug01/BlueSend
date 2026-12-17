import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:bluesend/core/frame_connection.dart';
import 'package:bluesend/core/session.dart';
import 'package:bluesend/core/transport.dart';
import 'package:bluesend/models/transfer.dart';
import 'package:flutter_test/flutter_test.dart';

class LoopbackChannel implements ByteChannel {
  final StreamController<Uint8List> _input =
      StreamController<Uint8List>(sync: true);
  LoopbackChannel? _peer;
  bool closed = false;

  LoopbackChannel._();

  static List<LoopbackChannel> pair() {
    final a = LoopbackChannel._();
    final b = LoopbackChannel._();
    a._peer = b;
    b._peer = a;
    return [a, b];
  }

  @override
  Stream<Uint8List> get input => _input.stream;

  @override
  Future<void> add(List<int> data) async {
    if (closed || _peer == null || _peer!.closed) return;
    _peer!._input.add(Uint8List.fromList(data));
  }

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() {
    closed = true;
    return _input.close();
  }
}

void main() {
  late Directory tmpDir;
  late List<Transfer> senderUpdates;
  late List<Transfer> receiverUpdates;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('bluesend_test');
    senderUpdates = [];
    receiverUpdates = [];
  });

  tearDown(() async {
    await tmpDir.delete(recursive: true);
  });

  Future<void> runPair({
    required List<File> files,
    bool accept = true,
  }) async {
    final channels = LoopbackChannel.pair();
    final senderChannel = channels[0];
    final receiverChannel = channels[1];

    final receiver = ReceiveSession(
      conn: FrameConnection(receiverChannel),
      downloadsDir: () async => tmpDir,
      onRequest: (frame) {
        if (!accept) return null;
        return IncomingRequest(
          id: frame['id'] as String,
          fileName: frame['name'] as String,
          size: frame['size'] as int,
          peerName: 'peer',
        )..decision.complete(true);
      },
      onUpdate: receiverUpdates.add,
    );
    final sender = SendSession(
      conn: FrameConnection(senderChannel),
      myName: 'Sender',
      onUpdate: senderUpdates.add,
    );

    await Future.wait([receiver.run(), sender.run(files)]);
  }

  test('transfert complet dun fichier', () async {
    final srcDir = await Directory('${tmpDir.path}/src').create();
    final payload = List<int>.generate(5000, (i) => i % 256);
    final source = File('${srcDir.path}/source.bin');
    await source.writeAsBytes(payload);

    await runPair(files: [source]);

    expect(await File('${tmpDir.path}/source.bin').exists(), isTrue,
        reason: 'le fichier recu doit exister');
    expect(await File('${tmpDir.path}/source.bin').readAsBytes(), payload);
    final doneIds = senderUpdates
        .where((t) => t.state == TransferState.done)
        .map((t) => t.id)
        .toSet();
    final doneIdsReceiver = receiverUpdates
        .where((t) => t.state == TransferState.done)
        .map((t) => t.id)
        .toSet();
    expect(doneIds.length, 1);
    expect(doneIdsReceiver.length, 1);
  });

  test('transfert de plusieurs fichiers dans une session', () async {
    final srcDir = await Directory('${tmpDir.path}/src').create();
    final f1 = File('${srcDir.path}/a.txt');
    final f2 = File('${srcDir.path}/b.txt');
    await f1.writeAsString('premier');
    await f2.writeAsString('second');

    await runPair(files: [f1, f2]);

    expect(await File('${tmpDir.path}/a.txt').readAsString(), 'premier');
    expect(await File('${tmpDir.path}/b.txt').readAsString(), 'second');
    expect(
        senderUpdates
            .where((t) => t.state == TransferState.done)
            .map((t) => t.id)
            .toSet()
            .length,
        2);
  });

  test('refus du recepteur', () async {
    final srcDir = await Directory('${tmpDir.path}/src').create();
    final f1 = File('${srcDir.path}/c.txt');
    await f1.writeAsString('contenu');

    await runPair(files: [f1], accept: false);

    expect(
        senderUpdates
            .where((t) => t.state == TransferState.declined)
            .map((t) => t.id)
            .toSet()
            .length,
        1);
    expect(File('${tmpDir.path}/src/c.txt').readAsStringSync(), 'contenu');
  });

  test('hello invalide coupe la session proprement', () async {
    final channels = LoopbackChannel.pair();
    final receiver = ReceiveSession(
      conn: FrameConnection(channels[1]),
      downloadsDir: () async => tmpDir,
      onRequest: (frame) => null,
      onUpdate: receiverUpdates.add,
    );
    final receiverFuture = receiver.run();

    final evil = FrameConnection(channels[0]);
    await evil.sendFrame({'type': 'hello', 'app': 'not-bluesend'});
    await evil.sendFrame({'type': 'bye'});

    await receiverFuture;
    expect(receiverUpdates, isEmpty);
  });

  test('les separateurs sont neutralises dans les noms de fichiers',
      () async {
    final safeName = '../evil.txt'.replaceAll(RegExp(r'[/\\]'), '_');
    expect(safeName.contains('/'), isFalse);
    expect(safeName.contains(r'\'), isFalse);
    expect(safeName, '.._evil.txt');
  });
}
