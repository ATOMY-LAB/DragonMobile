# ePaddle mobile (Flutter)

Repository: **[DragonMobile](https://github.com/ATOMY-LAB/DragonMobile)** (ATOMY-LAB). This tree is the standalone Flutter app (GPS + IMU); the **DragonSoul** monorepo remains focused on further EasyGPS hardware/software work.

## Development environments

Native shells live in two folders (shared Dart code stays in **`lib/`**):

| Platform | Path | IDE entry |
|----------|------|-----------|
| **iOS** | [`ios/`](ios/) | Open [`ios/Runner.xcworkspace`](ios/Runner.xcworkspace) in Xcode |
| **Android** | [`android/`](android/) | Open the [`android/`](android/) folder in Android Studio |

See **[docs/development/README.md](docs/development/README.md)** for commands, bundle/application IDs, and links to [iOS](docs/development/ios.md) vs [Android](docs/development/android.md) details.

Minimal **local-only** session app: GPS + accelerometer, live metrics (speed, SPM, DPS, distance) computed on-device in [`lib/metrics/paddle_metrics.dart`](lib/metrics/paddle_metrics.dart). No companion server or mockup UI.

Telemetry uses native GPS + sensors on device. **iOS** is the primary reference runtime; **Android** (`android/`) is included for emulator/device builds and CI. Foreground location and motion are used while recording; background location is not enabled.

See [docs/EPADDLE-RUN.md](docs/EPADDLE-RUN.md) for run, signing, and TestFlight notes (iOS-focused).

## Next steps

### Apple account and certificates

- Join the **[Apple Developer Program](https://developer.apple.com/programs/)** if you intend to install on physical devices beyond personal sideload experiments or to distribute via TestFlight/App Store.
- In [Apple Developer](https://developer.apple.com/account), create or reuse an **App ID** that matches the Xcode **bundle identifier** (see `ios/Runner.xcodeproj`; currently `com.atomylab.dragonmobile` unless you change it).
- Use **Xcode** (Signing & Capabilities on the Runner target) to attach your **team**, **development** provisioning for local runs, and **distribution** provisioning for release builds.

### Testing on iOS

- **Simulator**: good for UI flow and **simulated location**; accelerometer/motion for SPM-style metrics is **not** a substitute for a real device.
- **Physical iPhone**: required to validate **GPS + IMU** behavior end-to-end before wider rollout.

### Build and deployment options

| Approach | What it is |
|----------|------------|
| **Xcode only** | Open `ios/Runner.xcworkspace`, run on a device/simulator, then **Product → Archive** and distribute via Organizer to TestFlight or App Store Connect. No extra tooling. |
| **[Fastlane](https://fastlane.tools/)** | Ruby-based automation: match/signing, `gym`/`build_app`, `upload_to_testflight`, screenshots, metadata. Fits teams that want repeatable CLI pipelines from a Mac or CI. |
| **CI (e.g. GitHub Actions `macos-*`)** | Run `flutter build ipa` on a macOS runner; store signing assets as **encrypted secrets**; upload IPA with Fastlane, `xcrun altool`/`notarytool`, or App Store Connect API. Good when developers use Windows/Linux day-to-day. |
| **Managed CI (Codemagic, Bitrise, etc.)** | Hosted macOS + Flutter templates; often the fastest path to **IPA + TestFlight** without maintaining your own Mac fleet. |

Pick one path and stick to it for signing secrets and bundle ID discipline; mixing ad hoc manual uploads with CI without documenting certificates tends to break at the worst time.
