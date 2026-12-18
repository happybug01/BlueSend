import 'dart:convert';
import 'dart:typed_data';

class Protocol {
  static const appName = 'bluesend';
  static const version = 1;
  static const int frameLimit = 512 * 1024;

  static Uint8List encodeFrame(Map<String, dynamic> frame) {
    final bytes = utf8.encode('${jsonEncode(frame)}\n');
    return Uint8List.fromList(bytes);
  }

  static Map<String, dynamic> decodeFrame(String line) =>
      jsonDecode(line) as Map<String, dynamic>;

  static Map<String, dynamic> hello({required String deviceName, required String platform}) => {
        'type': 'hello',
        'app': appName,
        'ver': version,
        'name': deviceName,
        'platform': platform,
      };

  static Map<String, dynamic> sendRequest({
    required String id,
    required String fileName,
    required int size,
    required String mime,
  }) =>
      {
        'type': 'send',
        'id': id,
        'name': fileName,
        'size': size,
        'mime': mime,
      };

  static Map<String, dynamic> accept(String id) => {'type': 'accept', 'id': id};
  static Map<String, dynamic> decline(String id) => {'type': 'decline', 'id': id};
  static Map<String, dynamic> done(String id) => {'type': 'done', 'id': id};
  static Map<String, dynamic> ack(String id) => {'type': 'ack', 'id': id};
  static Map<String, dynamic> error(String id, String message) => {'type': 'error', 'id': id, 'message': message};
}
