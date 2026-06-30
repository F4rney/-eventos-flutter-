Events Flutter client

Files created:
- lib/main.dart
- lib/models/evento.dart
- lib/services/api_service.dart

How to run

1. Install Flutter SDK: https://flutter.dev/docs/get-started/install
2. From project root run:

```bash
flutter pub get
flutter run
```

Notes
- For Android emulator use base URL `http://10.0.2.2:8080` (configured in `lib/main.dart`).
- For iOS simulator use `http://localhost:8080`.
- For a real device use your machine IP (e.g. `http://192.168.0.10:8080`).
- Adjust API paths if your Java backend exposes different endpoints.
