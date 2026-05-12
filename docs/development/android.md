# Android development

## Primary paths

| What | Path |
|------|------|
| Gradle project root (open in Android Studio) | [`android/`](../../android/) |
| App module manifest (permissions, label) | [`android/app/src/main/AndroidManifest.xml`](../../android/app/src/main/AndroidManifest.xml) |
| Application ID / namespace | [`android/app/build.gradle.kts`](../../android/app/build.gradle.kts) (`applicationId`; currently `com.atomylab.dragonmobile`) |
| Kotlin entry (`MainActivity`) | [`android/app/src/main/kotlin/com/atomylab/dragonmobile/MainActivity.kt`](../../android/app/src/main/kotlin/com/atomylab/dragonmobile/MainActivity.kt) |

## Run / build

```bash
cd /path/to/DragonMobile   # repo root
flutter pub get
flutter run -d android
```

Or open the **`android/`** folder in **Android Studio** and run the `app` configuration.

Release APK/AAB:

```bash
flutter build apk
flutter build appbundle
```

## Notes

- **Location** runtime permission is requested by `geolocator`; coarse/fine location are declared in **`AndroidManifest.xml`**.
- **Accelerometer** does not require a runtime permission on typical phones; test IMU metrics on a **physical device** when possible.
