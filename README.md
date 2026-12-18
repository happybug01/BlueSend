# BlueSend

Transfert de fichiers entre appareils à proximité, **par Bluetooth** — inspiré de [LocalSend](https://localsend.org), mais sans Wi‑Fi ni serveur.

## Principe

- L'appareil qui **reçoit** démarre un serveur RFCOMM (Bluetooth Classic) et devient visible.
- L'appareil qui **envoie** découvre les appareils à portée, se connecte, puis transfère les fichiers.
- Protocole maison en trames JSON + binaire sur le flux RFCOMM (voir `lib/core/protocol.dart`).

## Plateformes

| Plateforme | Transport | État |
|---|---|---|
| Android | RFCOMM (`flutter_bluetooth_serial`) | ✅ envoi implémenté, réception à venir (pas de socket serveur dans le plugin 0.4.0) |
| Linux | RFCOMM via BlueZ (FFI) | 🚧 scaffolding |
| Windows | RFCOMM via WinRT | 🚧 scaffolding |
| macOS | L2CAP annoncé en BLE (Core Bluetooth) | 🚧 scaffolding |
| iOS | L2CAP annoncé en BLE (Core Bluetooth) | 🚧 scaffolding |

## Démarrer

```bash
flutter pub get
flutter test          # 16 tests (protocole, framing, sessions)
flutter run           # sur un appareil Android
```

## Compiler

```bash
flutter build linux --release   # ✅ testé (binaire build/linux/x64/release/bundle/bluesend)
flutter build apk --release     # ✅ testé (build/app/outputs/flutter-apk/app-release.apk)
flutter build windows --release # nécessite un hôte Windows
flutter build macos --release   # nécessite un hôte macOS
flutter build ios --release     # nécessite un hôte macOS + Xcode
```

## Variante Linux (toutes distributions)

Quatre variantes sont produites, toutes x86_64 (le cross-compile ARM64 n'est pas supporté
par Flutter depuis un hôte x86_64) :

- **AppImage** : `bluesend-v0.1.0-x86_64.AppImage` — universel : télécharger, `chmod +x`, exécuter
  (fonctionne sur la quasi-totalité des distributions, aucun système de paquets requis)
- **Portable** : `bluesend-linux-x86_64.tar.gz` — décompresser puis `./install.sh`
  (installe dans `~/.local` sans root, fonctionne sur Debian, Ubuntu, Fedora, Arch, etc.)
- **Paquet Debian** : `bluesend_0.1.0_amd64.deb` — `sudo apt install ./bluesend_0.1.0_amd64.deb`
  (Debian/Ubuntu/Mint et dérivés)
- **Paquet RPM** : `bluesend-0.1.0-1.x86_64.rpm` — `sudo dnf install ./bluesend-0.1.0-1.x86_64.rpm`
  (Fedora/openSUSE/RHEL et dérivés)
- **Flatpak** : manifest `packaging/flatpak/dev.bluesend.BlueSend.yml` (toute distribution avec Flatpak)

Dépendances requises : GTK3 et glib, présentes par défaut sur les bureaux Linux modernes.

## Versions minimales

| Plateforme | Minimum |
|---|---|
| Android | 9 (API 28) — APKs par architecture : `arm64-v8a`, `armeabi-v7a`, `x86_64` + APK universel |
| iOS | 15.0 |
| Linux | Toute distribution avec GTK3 (deb, rpm, AppImage, portable, Flatpak) |
| Windows | Installateur : `packaging/windows/bluesend.iss` (Inno Setup, à compiler sur un hôte Windows) |
| macOS | `.dmg` : `packaging/macos/README.md` (à compiler sur un hôte macOS) |

### Android

Les permissions Bluetooth sont déjà dans `android/app/src/main/AndroidManifest.xml`.
`flutter_bluetooth_serial` 0.4.0 étant ancien (AGP 8 / compileSdk 35), `android/build.gradle`
contient les contournements nécessaires (namespace + compileSdk + appcompat 1.6.1).

Sur Android 12+, la permission `BLUETOOTH_CONNECT` doit être demandée à l'exécution
(par ex. avec `permission_handler`) avant le scan ou la connexion.
