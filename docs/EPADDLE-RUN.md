# ePaddle mobile (Flutter)

Minimal **local-only** Flutter project ([DragonMobile](https://github.com/ATOMY-LAB/DragonMobile)): GPS + accelerometer during a session, with boatconnect-style live metrics computed on-device (see [`lib/metrics/paddle_metrics.dart`](../lib/metrics/paddle_metrics.dart)).

Platform-specific paths and IDE entry points: **[development/README.md](development/README.md)** (iOS vs Android).

## Native iOS Run

```bash
flutter pub get
flutter devices
flutter run -d <ios-device-or-simulator>
```

- **Native iOS is the supported runtime** for real GPS + accelerometer telemetry.
- **No backend** is required; there is no telemetry upload in this trimmed build.
- **Physical iPhone required for real IMU validation**: the iOS Simulator can help with layout and simulated location, but real paddling motion and accelerometer-derived SPM must be tested on device.
- **Signing for physical devices**: open `ios/Runner.xcworkspace` in Xcode, select the Runner target, choose your Apple Development Team, and update the bundle identifier if `com.atomylab.dragonmobile` is not available in your account.
- **Foreground-only permissions**: `ios/Runner/Info.plist` includes location and motion usage descriptions. Background location modes and entitlements are intentionally not enabled.

## TestFlight / App Store Checklist

- Confirm bundle ID, display name, version, and build number before archiving.
- Configure signing certificates and provisioning profiles in Xcode or Apple Developer.
- Test GPS and accelerometer metrics on a physical iPhone before TestFlight.
- Complete App Store privacy labels for location and motion sensor data.
- Document that telemetry is local-only unless a future backend/upload path is added.
- Confirm export compliance answers during App Store Connect submission.

## Metrics

- Haversine distance, rolling GPS speed, accelerometer peak-based SPM, DPS = speed / (SPM/60).
