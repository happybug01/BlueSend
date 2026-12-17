import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../widgets/incoming_request_card.dart';

class ReceiveScreen extends StatelessWidget {
  const ReceiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('BlueSend — Recevoir')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    state.serverRunning ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                    size: 56,
                    color: state.serverRunning ? Colors.blue : Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.serverRunning
                        ? 'Visible en tant que "${state.deviceName}"'
                        : 'Serveur arrêté',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Les appareils BlueSend à proximité peuvent se connecter et vous envoyer des fichiers.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: state.serverRunning ? state.stopServer : state.startServer,
                    icon: Icon(state.serverRunning ? Icons.stop : Icons.play_arrow),
                    label: Text(state.serverRunning ? 'Arrêter' : 'Démarrer la réception'),
                  ),
                  SwitchListTile(
                    title: const Text('Accepter automatiquement'),
                    value: state.autoAccept,
                    onChanged: (v) {
                      state.autoAccept = v;
                      state.notifyListeners();
                    },
                  ),
                ],
              ),
            ),
          ),
          if (state.statusMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(state.statusMessage!, style: const TextStyle(color: Colors.red)),
            ),
          for (final request in state.pendingRequests.values)
            IncomingRequestCard(request: request),
        ],
      ),
    );
  }
}
