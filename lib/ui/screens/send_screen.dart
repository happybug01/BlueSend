import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/device.dart';
import '../../state/app_state.dart';
import '../theme.dart';

class SendScreen extends StatelessWidget {
  const SendScreen({super.key});

  Future<void> _pickAndSend(
      BuildContext context, AppState state, PeerDevice device) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    final files = result.paths.whereType<String>().map(File.new).toList();
    if (files.isEmpty) return;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Envoi vers ${device.name}…'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    await state.sendFiles(device, files);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Envoyer'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.primary,
              ),
              onPressed: state.discovering ? null : state.refreshDevices,
              icon: state.discovering
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: state.devices.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 104,
                    width: 104,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEDEEF2),
                    ),
                    child: const Icon(Icons.bluetooth_searching_rounded,
                        size: 46, color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Aucun appareil trouvé',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Assurez-vous que le Bluetooth est activé\net que l’appareil est appairé.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed:
                        state.discovering ? null : state.refreshDevices,
                    icon: const Icon(Icons.search_rounded),
                    label: const Text('Rechercher'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: state.devices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final device = state.devices[i];
                return Card(
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleBadge(label: device.name),
                    title: Text(
                      device.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15.5),
                    ),
                    subtitle: Text(
                      device.bonded ? 'Appairé' : 'À proximité',
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12.5),
                    ),
                    trailing: const Icon(Icons.send_rounded,
                        color: AppColors.primary),
                    onTap: () => _pickAndSend(context, state, device),
                  ),
                );
              },
            ),
    );
  }
}
