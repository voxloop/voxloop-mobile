# voxloop Mobile

Die mobile App für das voxloop-Ökosystem.

voxloop ist eine Open-Source-Community für DIY-Projekte mit standardisierten
ESP32-Geräten. Diese Flutter-App verbindet, steuert und aktualisiert
voxloop-Geräte lokal über BLE und WiFi, ohne Cloud-Zwang und ohne Account.

## Features

- Gerätesuche und Verbindung per Bluetooth Low Energy
- Lokale Gerätesteuerung für voxloop-Projekte
- WLAN-Provisioning für kompatible Geräte
- OTA-Update-Flow über GitHub Releases
- iOS- und Android-Support über eine gemeinsame Flutter-Codebasis

## Tech Stack

- Flutter / Dart
- Riverpod
- `flutter_blue_plus` für BLE
- `multicast_dns` für lokale Discovery
- `shared_preferences` für lokale Persistenz

## Entwicklung

Voraussetzungen:

- Flutter SDK auf dem stabilen Channel
- Xcode für iOS-Entwicklung
- Android Studio oder Android SDK für Android-Entwicklung

Lokaler Start:

```bash
flutter pub get
flutter run
```

Tests und Analyse:

```bash
flutter analyze lib test
flutter test
```

## Repository-Regeln

- Nur produktrelevanter App-Code und die Root-`README.md` gehören ins Repo.
- Lokale Planungs-, Agenten- und KI-Artefakte sind bewusst per `.gitignore`
  ausgeschlossen.
- Build-Artefakte, Logs und lokale Editor-Dateien werden nicht versioniert.
