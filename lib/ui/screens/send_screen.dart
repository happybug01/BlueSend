import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/device.dart';
import '../../state/app_state.dart';

class SendScreen extends StatelessWidget {
  const SendScreen({super.key});

  Future<void> _pickAndSend(BuildContext context, AppState state, PeerDevice device) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    final files = result.paths.whereType<String>().map(File.new).toList();
    if (files.isEmpty) return;
    await state.sendFiles(device, files);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('BlueSend — Envoyer'),
        actions: [
          IconButton(
            icon: state.discovering
                ? const SizedBox(
                    width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: state.discovering ? null : state.refreshDevices,
          ),
        ],
      ),
      body: state.devices.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bluetooth_searching, size: 56, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Aucun appareil trouvé'),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: state.discovering ? null : state.refreshDevices,
                    icon: const Icon(Icons.search),
                    label: const Text('Rechercher'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: state.devices.length,
              itemBuilder: (context, i) {
                final device = state.devices[i];
                return ListTile(
                  leading: Icon(device.bonded ? Icons.bluetooth : Icons.bluetooth_searching),
                  title: Text(device.name),
                  subtitle: Text(device.address),
                  trailing: const Icon(Icons.send),
                  onTap: () => _pickAndSend(context, state, device),
                );
              },
            ),
    );
  }
}
