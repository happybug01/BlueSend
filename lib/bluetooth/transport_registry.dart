import 'dart:io';

import '../core/transport.dart';
import 'android_transport.dart';
import 'stub_transport.dart';

Transport createTransport() {
  if (Platform.isAndroid) return AndroidBluetoothTransport();
  return UnsupportedTransport(Platform.operatingSystem);
}
