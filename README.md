# AI Wardrobe Stylist (Flutter Android App)

This folder contains the complete Flutter front end implementing [`../FRONTEND_SPEC.md`](../FRONTEND_SPEC.md) against the Wardrobe API in `../WARDROBE PROJECT/wardrobe_service/`.

## Build & Install (on a laptop with Flutter SDK)

1. Start MongoDB, the Model API (port `8000`), and the Wardrobe API:
   ```bash
   uvicorn main:app --host 0.0.0.0 --port 8001
   ```
2. Find your laptop's local IP address (e.g. `ipconfig` on Windows, `192.168.x.x`).
3. Inside `wardrobe_app/`:
   ```bash
   flutter pub get
   flutter analyze
   # Android emulator (uses default http://10.0.2.2:8001):
   flutter run
   # Real Android phone on the same Wi-Fi:
   flutter run --dart-define=API_URL=http://<laptop-ip>:8001
   # Or build an APK:
   flutter build apk --dart-define=API_URL=http://<laptop-ip>:8001
   ```

> **Note:** If your installed Flutter version uses a newer Gradle/AGP version and asks to upgrade Android files, run `flutter create --platforms=android .` inside `wardrobe_app/` and ensure `android/app/src/main/AndroidManifest.xml` still includes:
> - `<uses-permission android:name="android.permission.INTERNET" />`
> - `android:usesCleartextTraffic="true"` on `<application>`
