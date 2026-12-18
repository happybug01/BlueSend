import 'dart:convert';

import 'package:bluesend/core/protocol.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Protocol', () {
    test('encodeFrame termine par un saut de ligne', () {
      final bytes = Protocol.encodeFrame({'type': 'hello', 'name': 'A'});
      expect(utf8.decode(bytes).endsWith('\n'), isTrue);
    });

    test('encodeFrame puis decodeFrame fait un aller-retour', () {
      final frame = Protocol.hello(deviceName: 'Pixel', platform: 'android');
      final decoded = Protocol.decodeFrame(
          utf8.decode(Protocol.encodeFrame(frame)).trim());
      expect(decoded['type'], 'hello');
      expect(decoded['app'], 'bluesend');
      expect(decoded['name'], 'Pixel');
      expect(decoded['ver'], 1);
    });

    test('sendRequest contient id, nom, taille et mime', () {
      final frame = Protocol.sendRequest(
          id: 'ab', fileName: 'photo.jpg', size: 42, mime: 'image/jpeg');
      expect(frame['type'], 'send');
      expect(frame['id'], 'ab');
      expect(frame['name'], 'photo.jpg');
      expect(frame['size'], 42);
      expect(frame['mime'], 'image/jpeg');
    });

    test('trames de décision', () {
      expect(Protocol.accept('x')['type'], 'accept');
      expect(Protocol.decline('x')['type'], 'decline');
      expect(Protocol.done('x')['type'], 'done');
      expect(Protocol.ack('x')['type'], 'ack');
      expect(Protocol.error('x', 'boom')['message'], 'boom');
    });

    test('decodeFrame accepte les entiers et chaines JSON', () {
      final decoded = Protocol.decodeFrame('{"size": 12, "name": "a"}');
      expect(decoded['size'], 12);
      expect(decoded['name'], 'a');
    });
  });
}
