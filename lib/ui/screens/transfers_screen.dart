import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../widgets/transfer_tile.dart';

class TransfersScreen extends StatelessWidget {
  const TransfersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('BlueSend — Transferts')),
      body: state.transfers.isEmpty
          ? const Center(child: Text('Aucun transfert pour le moment'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: state.transfers.length,
              itemBuilder: (context, i) => TransferTile(transfer: state.transfers[i]),
            ),
    );
  }
}
