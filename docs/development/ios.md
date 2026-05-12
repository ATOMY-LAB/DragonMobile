# iOS development

## Primary paths

| What | Path |
|------|------|
| Xcode workspace (always open this, not the `.xcodeproj` alone) | [`ios/Runner.xcworkspace`](../../ios/Runner.xcworkspace) |
| Xcode project | [`ios/Runner.xcodeproj/`](../../ios/Runner.xcodeproj/) |
| Info.plist (permissions copy, display name) | [`ios/Runner/Info.plist`](../../ios/Runner/Info.plist) |
| Bundle identifier | Set in Xcode / `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`; currently `com.atomylab.dragonmobile`) |

## Run / build

```bash
cd /path/to/DragonMobile   # repo root
flutter pub get
flutter run -d ios
```

Archive for TestFlight: open **`ios/Runner.xcworkspace`** in Xcode → select a device → **Product → Archive**.

## Notes

- Simulator is fine for UI; **GPS + accelerometer** validation needs a **physical iPhone**.
- Foreground location + motion usage strings live in **`Info.plist`** (see also [EPADDLE-RUN.md](../EPADDLE-RUN.md)).
