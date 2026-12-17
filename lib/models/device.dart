class PeerDevice {
  final String address;
  final String name;
  final int rssi;
  final bool bonded;
  PeerDevice({
    required this.address,
    required this.name,
    required this.rssi,
    this.bonded = false,
  });

  @override
  bool operator ==(Object other) => other is PeerDevice && other.address == address;
  @override
  int get hashCode => address.hashCode;
}
