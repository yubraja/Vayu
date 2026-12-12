# Vayu · वायु

**An ESP32 air-quality sensor plus a Flutter app that turns its readings into a live pollution map.**

Vayu reads PM2.5, temperature and humidity from a low-cost ESP32 sensor over Bluetooth,
averages the readings across the visible map area, and colours the map by AQI so you can
see which streets are safe to walk. Saved locations are monitored in the background and
you get a notification when the air gets worse.

<p align="center">
  <a href="docs/index.html"><b>▶ Open the interactive preview</b></a>
  &nbsp;·&nbsp;
  <a href="docs/index.html?screen=quality">Air quality screen</a>
  &nbsp;·&nbsp;
  <a href="docs/index.html?screen=device">Device screen</a>
  &nbsp;·&nbsp;
  <a href="docs/index.html?screen=profile">Profile</a>
</p>

> The preview in `docs/` is a runnable web mock-up of the Flutter screens — no device or
> Bluetooth needed. The native app itself needs a phone with BLE.

---

## Contents

- [Screens](#screens)
- [Architecture](#architecture)
- [Repository layout](#repository-layout)
- [Getting started](#getting-started)
- [Backend & configuration](#backend--configuration)
- [Hardware](#hardware)
- [Tests](#tests)
- [Conventions](#conventions)
- [Roadmap](#roadmap)

---

## Screens

| Screen | What it does | Entry point |
| --- | --- | --- |
| **Splash** | Restores the session from secure storage, then routes to Home or Welcome. | `features/home/presentation/splash_screen.dart` |
| **Map** | `flutter_map` view with AQI circles; re-samples the visible bounds on pan/zoom and averages the nearest sensors. Search, "use my location", favourites. | `features/map/presentation/map_screen.dart` |
| **Air Quality** | Gauge, PM2.5 / temperature / humidity cards, health suggestion, 6-hour trend and the saved-location list. | `features/air_quality/presentation/air_quality_screen.dart` |
| **Device** | `flutter_blue_plus` scan → connect → subscribe to notifications → live value stream. | `features/device/presentation/device_screen.dart` |
| **Auth** | Welcome, signup, login, forgot password, PIN verification. `flutter_bloc` handles state. | `features/auth/presentation/` |
| **Profile** | Profile view, edit profile, change password, AQI colour guide, logout. | `features/profile/presentation/` |

Bottom-tab shell: **Map · Air · Device · Profile** (`features/home/presentation/home_screen.dart`).

---

## Architecture

Feature-first, with a thin shared core. A feature owns its screen, its widgets, its state
and its data source; anything two features need lives in `core/` or `shared/`.

```
lib/
├── core/                 shared plumbing, no UI
│   ├── config/           API base URL and endpoint builders
│   ├── database/         sqflite helpers for the offline cache
│   ├── layout/           responsive breakpoint helper
│   ├── models/           User, SignupUser, PollutionData, FavoriteLocation, RoutePoint
│   ├── network/          HTTP client, interceptor, overrides, ApiResponse
│   ├── storage/          secure storage for tokens, user and favourites
│   └── theme/            colours, spacing, AQI band colours
├── features/
│   ├── air_quality/  data/ · presentation/ (+widgets)
│   ├── auth/         application/ (bloc) · data/ · presentation/ (+widgets)
│   ├── device/       application/ (BLE manager) · data/ · presentation/ (+widgets)
│   ├── home/         presentation/ (shell, splash, mode select)
│   ├── map/          domain/ · presentation/ (+widgets)
│   └── profile/      application/ · presentation/ (+widgets)
├── shared/
│   ├── services/     notifications, background service, background fetch
│   ├── utils/        aqi_utils, geo_utils, fonts, formatters
│   └── widgets/      toast, shimmer, buttons used across features
└── main.dart             app bootstrap, theme, route table
```

**Layering rules**

1. `presentation` → `application` → `data`. Never the other way round.
2. `core/` and `shared/` never import from `features/`.
3. Widgets that are only used by one screen stay in that feature's `presentation/widgets/`.
4. Colours and spacing come from `core/theme` — no raw hex in widgets.

State management: `provider` for the Bluetooth manager and app-level providers,
`flutter_bloc` for the auth flows. Persistence: `flutter_secure_storage` for credentials,
`sqflite` for sensor history, `shared_preferences` for the connected device id.

---

## Repository layout

```
Vayu/
├── mobile_app/                 Flutter application
│   ├── lib/                    (see Architecture)
│   ├── assets/                 images + svg icons
│   ├── android/ ios/ linux/ macos/ windows/ web/
│   ├── test/                   widget + unit tests
│   └── pubspec.yaml
├── firmware/
│   └── vayu_ble/               ESP32 Arduino sketch (BLE GATT server)
├── docs/
│   ├── index.html              interactive browser preview of the UI
│   ├── app.css · app.js
│   └── flutter_app_readme.md   stock Flutter notes, kept for reference
├── .gitignore
└── README.md
```

---

## Getting started

**Prerequisites** — Flutter 3.19+ (Dart ≥ 3.2.5), Android Studio or Xcode, and an Android
device running API 21+ with Bluetooth LE (the iOS simulator and most emulators have no BLE).

```bash
git clone https://github.com/yubraja/Vayu.git
cd Vayu/mobile_app

flutter --version          # confirm the SDK is on PATH
flutter pub get
flutter devices

# on a physical phone
flutter run

# build an installable APK
flutter build apk --release
```

Android permissions already declared in `AndroidManifest.xml`: fine/coarse/background
location, Bluetooth scan + connect, internet, foreground service and exact alarms.
Grant location and "nearby devices" on first launch, otherwise the map stays empty and
the scan list is blank.

**Preview the UI without a device**

```bash
cd docs && python3 -m http.server 8000   # then open http://localhost:8000
```

---

## Backend & configuration

The app talks to a REST backend. The base URL is compiled in through `--dart-define`, so no
host names live in source:

```bash
flutter run --dart-define=VAYU_API_URL=https://bitglobalservice.com
```

| Endpoint | Used by |
| --- | --- |
| `POST /sensorDatas/list/filter` | map sampling, dashboard, device readings — one call per parameter (`kei` 0 = PM2.5, 1 = humidity, 2 = temperature) |
| `/auth/*` (login, signup, refresh) | `features/auth/data/auth_repository.dart` |
| `/users/*` (profile update, password) | `features/auth/data/edit_profile_repository.dart` |

Readings are cached in sqflite, so a dropped connection shows the last known values instead
of an empty screen. A background service refreshes favourites roughly every 15 minutes and
raises a local notification when a location crosses into a worse AQI band.

---

## Hardware

`firmware/vayu_ble/vayu_ble.ino` turns an ESP32 into a BLE GATT server:

| Item | Value |
| --- | --- |
| Device name | `ESP32` |
| Service UUID | `4fafc201-1fb5-459e-8fcc-c5c9c331914b` |
| Characteristic UUID | `beb5483e-36e1-4688-b7f5-ea07361b26a8` |
| Properties | read · write · notify · indicate |
| Payload | 4-byte little-endian counter (baseline sketch) |

Flash it with the Arduino IDE (ESP32 board support installed), open the serial monitor at
115200 baud, and confirm it prints `Waiting a client connection to notify...`. The sketch as
committed streams a counter — wire your sensor read into `loop()` and send the real payload.
The service and characteristic UUIDs are already what the app scans for.

---

## Tests

```bash
cd mobile_app
flutter analyze
flutter test
```

`test/widget_test.dart` covers AQI banding, colour fallbacks and the brand palette — it runs
without a device, Bluetooth or network.

---

## Conventions

- **Branches** — `feat/<topic>`, `fix/<topic>`, `chore/<topic>`.
- **Commits** — imperative subject, ≤ 72 characters, body explains the *why*.
- **Naming** — files `snake_case.dart`, classes `PascalCase`, constants `kCamelCase`.
- **Imports** — `package:vayu/...` absolute for cross-feature, relative only inside a folder.
- **Formatting** — `dart format .` before every commit; CI runs `flutter analyze`.

---

## Roadmap

- [ ] Replace the counter payload in the firmware with real PM2.5/T/RH frames
- [ ] Move the map sampling from per-visible-point requests to one bounding-box query
- [ ] Offline queue that replays unsent readings when the connection returns
- [ ] Widget tests for the map and air-quality screens
- [ ] Dark theme (`core/theme` is already the single source of colours)
- [ ] Replace the JKS debug signing config before any store release

---

## License

No license file is committed yet. Until one is added, all rights are reserved by the
author — open an issue if you would like to reuse the code.
