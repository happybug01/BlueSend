import '../../models/transfer.dart';
import '../theme.dart';
import 'package:flutter/material.dart';

class TransferTile extends StatelessWidget {
  final Transfer transfer;
  const TransferTile({super.key, required this.transfer});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (transfer.state) {
      TransferState.waiting => ('En attente', AppColors.muted),
      TransferState.active => ('En cours', AppColors.primary),
      TransferState.done => ('Terminé', AppColors.success),
      TransferState.declined => ('Refusé', AppColors.warning),
      TransferState.failed => ('Échec', AppColors.danger),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleBadge(
                  label: transfer.fileName,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transfer.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${transfer.direction == TransferDirection.incoming ? 'Reçu de' : 'Envoyé vers'} ${transfer.peerName} · ${formatBytes(transfer.size)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                StatusChip(label: label, color: color),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: transfer.isTerminal ? 1 : transfer.progress,
                minHeight: 5,
                backgroundColor: const Color(0xFFEDEEF2),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
