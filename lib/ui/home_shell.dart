import 'package:flutter/material.dart';

import 'screens/receive_screen.dart';
import 'screens/send_screen.dart';
import 'screens/transfers_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const ReceiveScreen(),
      const SendScreen(),
      const TransfersScreen(),
    ];
    return Scaffold(
      body: screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.download), label: 'Recevoir'),
          NavigationDestination(icon: Icon(Icons.upload), label: 'Envoyer'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Transferts'),
        ],
      ),
    );
  }
}
