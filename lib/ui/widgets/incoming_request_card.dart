import '../../core/session.dart';
import '../theme.dart';
import 'package:flutter/material.dart';

class IncomingRequestCard extends StatelessWidget {
  final IncomingRequest request;
  const IncomingRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            const CircleBadge(label: '?'),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${request.peerName} veut envoyer un fichier',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${request.fileName} · ${formatBytes(request.size)}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.success.withOpacity(0.15),
                foregroundColor: AppColors.success,
              ),
              icon: const Icon(Icons.check_rounded),
              tooltip: 'Accepter',
              onPressed: () => request.decision.complete(true),
            ),
            IconButton.filledTonal(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.danger.withOpacity(0.12),
                foregroundColor: AppColors.danger,
              ),
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Refuser',
              onPressed: () => request.decision.complete(false),
            ),
          ],
        ),
      ),
    );
  }
}
