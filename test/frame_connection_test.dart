import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bluesend/core/frame_connection.dart';
import 'package:bluesend/core/transport.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryByteChannel implements ByteChannel {
  final StreamController<Uint8List> _controller =
      StreamController<Uint8List>(sync: true);
  final List<Uint8List> received = [];

  @override
  Stream<Uint8List> get input => _controller.stream;

  @override
  Future<void> add(List<int> data) async {
    received.add(Uint8List.fromList(data));
  }

  void emit(List<int> data) => _controller.add(Uint8List.fromList(data));

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() => _controller.close();
}

void main() {
  group('FrameConnection', () {
    test('lit une trame JSON en un seul morceau', () async {
      final channel = _InMemoryByteChannel();
      final conn = FrameConnection(channel);
      final future = conn.readFrame();
      channel.emit(const Utf8Encoder().convert('{"type":"hello"}\n'));
      final frame = await future;
      expect(frame['type'], 'hello');
    });

    test('lit une trame JSON fragmentée en plusieurs morceaux', () async {
      final channel = _InMemoryByteChannel();
      final conn = FrameConnection(channel);
      final future = conn.readFrame();
      channel.emit(const Utf8Encoder().convert('{"type":"he'));
      channel.emit(const Utf8Encoder().convert('llo","n'));
      channel.emit(const Utf8Encoder().convert('ame":"x"}\n'));
      final frame = await future;
      expect(frame['type'], 'hello');
      expect(frame['name'], 'x');
    });

    test('lit deux trames envoyées dans un seul morceau', () async {
      final channel = _InMemoryByteChannel();
      final conn = FrameConnection(channel);
      final first = conn.readFrame();
      channel.emit(const Utf8Encoder().convert('{"a":1}\n{"b":2}\n'));
      expect((await first)['a'], 1);
    });

    test('readBlob reconstitue exactement n octets et garde le surplus', () async {
      final channel = _InMemoryByteChannel();
      final conn = FrameConnection(channel);
      final blob = conn.readBlob(4);
      channel.emit([1, 2, 3, 4, 5, 6]);
      expect(await blob, [1, 2, 3, 4]);
    });

    test('readBlob sur plusieurs morceaux', () async {
      final channel = _InMemoryByteChannel();
      final conn = FrameConnection(channel);
      final blob = conn.readBlob(5);
      channel.emit([1, 2]);
      channel.emit([3]);
      channel.emit([4, 5, 9]);
      expect(await blob, [1, 2, 3, 4, 5]);
    });

    test('sendFrame produit du JSON termine par saut de ligne', () async {
      final channel = _InMemoryByteChannel();
      final conn = FrameConnection(channel);
      await conn.sendFrame({'type': 'hello'});
      final text = const Utf8Decoder().convert(channel.received.single);
      expect(text.endsWith('\n'), isTrue);
      expect(text.contains('hello'), isTrue);
    });
  });
}
