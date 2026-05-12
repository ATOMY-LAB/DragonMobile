# Development environments

Shared Dart/UI code lives under **`lib/`** at the repo root. Native tooling is split by platform:

| Environment | Native project path | Detailed guide |
|-------------|---------------------|----------------|
| **iOS** | [`ios/`](../../ios/) | [ios.md](ios.md) |
| **Android** | [`android/`](../../android/) | [android.md](android.md) |

From the repository root, typical Flutter commands:

```bash
flutter pub get
flutter devices
flutter run -d <device-id>
```

Use **`-d`** to pick an attached iPhone (`flutter run -d ios`) or Android device/emulator (`flutter run -d android`).
