import '../../core/session.dart';
import 'package:flutter/material.dart';

class IncomingRequestCard extends StatelessWidget {
  final IncomingRequest request;
  const IncomingRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.inbox),
        title: Text('${request.peerName} veut envoyer « ${request.fileName} »'),
        subtitle: Text('${request.size} octets'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.check, color: Colors.green),
              tooltip: 'Accepter',
              onPressed: () => request.decision.complete(true),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              tooltip: 'Refuser',
              onPressed: () => request.decision.complete(false),
            ),
          ],
        ),
      ),
    );
  }
}
