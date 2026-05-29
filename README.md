# Akhdani Reimburse

A small Flutter mobile application for employee meal reimbursement requests.

## Features

- Splash screen with app logo and version number.
- Login screen backed by a small Node.js backend service.
- Main screen with one menu: Reimburse Form.
- Meal reimbursement form with date, meal location, and total cost fields.
- Offline-first saving: requests are stored locally first, then synced when a network connection is available.

## Architecture

- `lib/screens/` contains the app screens.
- `lib/models/` contains data models.
- `lib/services/` contains the API client, auth service, local repository, and sync service.
- `backend/` contains a small Node.js backend.
- Local persistence uses `shared_preferences`.
- Network state uses `connectivity_plus`.

## Backend

The Node backend exposes:

- `GET /health`
- `POST /api/login`
- `GET /api/reimbursements`
- `POST /api/reimbursements`

Run it with:

```sh
cd backend
npm start
```

The backend listens on port `3000` by default and stores reimbursements in `backend/data/reimbursements.json`.

## Flutter App

```sh
flutter pub get
flutter run
```

For Android emulator, the default API base URL is `http://10.0.2.2:3000`.

For web or iOS simulator, pass a local URL:

```sh
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

For a physical phone, use your computer's LAN IP address:

```sh
flutter run --dart-define=API_BASE_URL=http://YOUR_LAN_IP:3000
```

## Verification

```sh
cd backend
npm test

cd ..
flutter analyze
flutter test
flutter build web
```

Android APK builds on this machine currently require repairing the local Android NDK at:

```text
C:\Users\mraif\AppData\Local\Android\sdk\ndk\28.2.13676358
```

Flutter reported that this NDK install is missing `source.properties`.
