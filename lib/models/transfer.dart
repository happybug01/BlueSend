enum TransferDirection { incoming, outgoing }

enum TransferState { waiting, active, done, declined, failed }

class Transfer {
  final String id;
  final String fileName;
  final int size;
  final TransferDirection direction;
  final String peerName;
  TransferState state;
  int transferred;
  String? error;

  Transfer({
    required this.id,
    required this.fileName,
    required this.size,
    required this.direction,
    required this.peerName,
    this.state = TransferState.waiting,
    this.transferred = 0,
    this.error,
  });

  double get progress => size <= 0 ? 0 : transferred / size;

  bool get isTerminal =>
      state == TransferState.done || state == TransferState.declined || state == TransferState.failed;
}
