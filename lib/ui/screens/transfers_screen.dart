import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/transfer_tile.dart';

class TransfersScreen extends StatelessWidget {
  const TransfersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Transferts')),
      body: state.transfers.isEmpty
          ? const Center(
              child: Text(
                'Aucun transfert pour le moment',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: state.transfers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) =>
                  TransferTile(transfer: state.transfers[i]),
            ),
    );
  }
}
