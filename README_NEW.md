# MySoul — Kiblat features

This repository contains the MySoul Flutter app with enhanced Kiblat features added.

Features added in this change set:

- Region selector (dropdown) and "Use Location" button
- All Regions modal with searchable list
- Cycle All: automatically cycle through predefined regions and update kiblat direction
- Real-time compass integration using `flutter_compass` with smoothing
- Compass accuracy indicator and calibration guidance
- Persist selected region using `shared_preferences`
- Unit test for qibla calculation in `test/qibla_direction_test.dart`

How to run
1. Install packages:
```powershell
cd "c:\SEMESTER 5\MobileFlutter\Aplication_MySoul\mysoul"
flutter pub get
```

2. Analyze:
```powershell
flutter analyze
```

3. Run tests:
```powershell
flutter test
```

4. Run on device:
```powershell
flutter run -d <device-id>
```

Troubleshooting
- If `flutter pub get` fails due to dependency conflicts, try:
  - `flutter pub cache repair`
  - Downgrading `flutter_compass` version in `pubspec.yaml` (e.g., `^0.8.1`).
- If `flutter_compass` API mismatches appear at compile time, report the error and I will adjust the code.

Notes
- For accurate results, enable location permissions and calibrate the device compass (move device in figure-8).
- The dialog 'All Regions' supports searching and tapping a region to select it.

Contact
- If you want more features (custom region list, import/export, or visual polish), tell me which and I'll implement them.
