# BlueSend

Transfert de fichiers entre appareils à proximité, **par Bluetooth** — inspiré de [LocalSend](https://localsend.org), mais sans Wi‑Fi ni serveur.

## Principe

- L'appareil qui **reçoit** démarre un serveur RFCOMM (Bluetooth Classic) et devient visible.
- L'appareil qui **envoie** découvre les appareils à portée, se connecte, puis transfère les fichiers.
- Protocole maison en trames JSON + binaire sur le flux RFCOMM (voir `lib/core/protocol.dart`).

## Plateformes

| Plateforme | Transport | État |
|---|---|---|
| Android | RFCOMM (`flutter_bluetooth_serial`) | ✅ implémenté |
| Linux | RFCOMM via BlueZ (FFI) | 🚧 scaffolding |
| Windows | RFCOMM via WinRT | 🚧 scaffolding |
| macOS | L2CAP annoncé en BLE (Core Bluetooth) | 🚧 scaffolding |
| iOS | L2CAP annoncé en BLE (Core Bluetooth) | 🚧 scaffolding |

## Démarrer

```bash
flutter create . --platforms=android,ios,linux,macos,windows   # génère le scaffolding plateformes
flutter pub get
flutter run
```

Les permissions Bluetooth Android sont déjà documentées dans `android/README.md`.
