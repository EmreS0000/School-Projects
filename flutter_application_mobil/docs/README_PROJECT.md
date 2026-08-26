# DiscoverMe — Project Overview

DiscoverMe is a production-oriented Flutter app for personal place exploration. It lets users save places, take photos, attach notes, view locations on a map, and build a personal discovery archive.

## Key features
- Save places with photos, notes, tags, category and rating
- GPS-based location capture and map view with markers
- Camera capture and gallery picking
- Offline cache (Hive) with Firestore sync
- Clean Architecture with Riverpod state management

## Main packages
- firebase_core / cloud_firestore / firebase_auth — backend data store and auth
- flutter_riverpod — state management
- image_picker / permission_handler — camera and gallery
- google_maps_flutter / geolocator — maps and GPS
- hive / hive_flutter — local caching and offline

## Setup (high-level)
1. Install Flutter 3.x (stable) and ensure Android SDK is set up.
2. Create a Firebase project and add Android & iOS apps. Copy `google-services.json` and `GoogleService-Info.plist` to the respective platform folders.
3. Enable Firestore in Firebase Console and configure rules for the app.
4. Add Google Maps API key to `AndroidManifest.xml` and iOS `AppDelegate` as per plugin docs.
5. Run `flutter pub get`.
6. Run the app on a device/emulator. Grant location and camera permissions when prompted.

For detailed steps, see `docs/SETUP.md` (coming soon).
