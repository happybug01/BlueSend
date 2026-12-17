import '../../models/transfer.dart';
import 'package:flutter/material.dart';

class TransferTile extends StatelessWidget {
  final Transfer transfer;
  const TransferTile({super.key, required this.transfer});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        transfer.direction == TransferDirection.incoming ? Icons.download : Icons.upload,
      ),
      title: Text(transfer.fileName, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(value: transfer.isTerminal ? 1 : transfer.progress),
          const SizedBox(height: 4),
          Text(
            '${transfer.transferred} / ${transfer.size} octets — ${_label(transfer)}',
          ),
        ],
      ),
      trailing: switch (transfer.state) {
        TransferState.done => const Icon(Icons.check, color: Colors.green),
        TransferState.failed => const Icon(Icons.error, color: Colors.red),
        TransferState.declined => const Icon(Icons.block, color: Colors.orange),
        _ => null,
      },
    );
  }

  String _label(Transfer t) => switch (t.state) {
        TransferState.waiting => 'en attente',
        TransferState.active => 'en cours',
        TransferState.done => 'terminé',
        TransferState.declined => 'refusé',
        TransferState.failed => 'échec',
      };
}
