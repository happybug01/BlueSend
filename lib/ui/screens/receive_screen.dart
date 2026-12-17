import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/incoming_request_card.dart';

class ReceiveScreen extends StatelessWidget {
  const ReceiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final running = state.serverRunning;
    return Scaffold(
      appBar: AppBar(title: const Text('Recevoir')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const SizedBox(height: 8),
          Container(
            height: 120,
            width: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: running ? AppColors.primarySoft : const Color(0xFFEDEEF2),
            ),
            child: Icon(
              running ? Icons.bluetooth : Icons.bluetooth_disabled,
              size: 52,
              color: running ? AppColors.primary : AppColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              running ? 'Appareil visible' : 'Réception désactivée',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              running
                  ? '« ${state.deviceName} » — les appareils BlueSend à proximité peuvent vous envoyer des fichiers.'
                  : 'Activez la réception pour être visible des appareils BlueSend à proximité.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: running ? state.stopServer : state.startServer,
            icon: Icon(running ? Icons.stop_rounded : Icons.play_arrow_rounded),
            label: Text(running ? 'Arrêter' : 'Activer la réception'),
          ),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              value: state.autoAccept,
              onChanged: (v) => state.autoAcceptOn = v,
              title: const Text('Accepter automatiquement',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              subtitle: const Text(
                'Sans demander de confirmation',
                style: TextStyle(color: AppColors.muted, fontSize: 12.5),
              ),
            ),
          ),
          if (state.statusMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                state.statusMessage!,
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ),
          for (final request in state.pendingRequests.values)
            IncomingRequestCard(request: request),
        ],
      ),
    );
  }
}
