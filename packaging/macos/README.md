# Packaging macOS

Le .app et le .dmg doivent être produits sur un hôte macOS avec Xcode :

```bash
flutter build macos --release
```

Puis créer le .dmg (hdiutil) ou le signer/notariser :

```bash
hdiutil create -volname BlueSend -srcfolder build/macos/Build/Products/Release/BlueSend.app -ov -format UDZO BlueSend-0.1.0.dmg
```

Pour distribution hors App Store, signer et notariser avec `codesign` + `xcrun notarytool`
(certificat Apple Developer requis).
