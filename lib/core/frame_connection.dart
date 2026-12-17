import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:async/async.dart';

import 'protocol.dart';
import 'transport.dart';

class FrameConnection {
  final ByteChannel _channel;
  late final StreamQueue<Uint8List> _queue;
  final _buffer = BytesBuilder();

  FrameConnection(this._channel) {
    _queue = StreamQueue<Uint8List>(_channel.input);
  }

  Future<void> sendFrame(Map<String, dynamic> frame) => _channel.add(Protocol.encodeFrame(frame));

  Future<Map<String, dynamic>> readFrame() async {
    while (true) {
      final idx = _buffer.toBytes().indexOf(0x0a);
      if (idx >= 0) {
        final line = utf8.decode(_buffer.takeBytes().sublist(0, idx)).trim();
        if (line.isNotEmpty) return Protocol.decodeFrame(line);
        continue;
      }
      if (await _queue.next.timeout(const Duration(seconds: 30)) case final chunk) {
        _buffer.add(chunk);
      }
    }
  }

  Future<void> sendBlob(Uint8List bytes) => _channel.add(bytes);

  Future<Uint8List> readBlob(int length) async {
    final out = BytesBuilder(copy: true);
    while (out.length < length) {
      final chunk = await _queue.next.timeout(const Duration(seconds: 60));
      out.add(chunk);
    }
    final all = out.takeBytes();
    if (all.length > length) {
      final leftover = Uint8List.fromList(all.sublist(length));
      _buffer.add(leftover);
    }
    return Uint8List.fromList(all.sublist(0, length));
  }

  Future<void> close() => _channel.close();
}
