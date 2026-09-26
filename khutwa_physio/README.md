# Khutwa Physio

The Flutter app for both sides of Khutwa: patients book home or online
physiotherapy sessions, therapists run their day (requests, visits,
sessions, earnings). It talks to the NestJS API in `../backend`.

Requires Flutter 3.41.6 or newer (`sdk: ^3.11.4`).

## Run

```sh
flutter pub get
flutter run \
  --dart-define=API_URL=http://10.0.2.2:3000 \
  --dart-define=MAP_TILE_URL=https://tile.openstreetmap.org/{z}/{x}/{y}.png
```

Build-time settings (`--dart-define`):

| Name | Default | Purpose |
|---|---|---|
| `API_URL` | the deployed API | Backend origin, without `/api`. `10.0.2.2` reaches the host from the Android emulator. |
| `MAP_TILE_URL` | OpenStreetMap public tiles | Raster tile template. OSM's public servers are for development and light use only — use a commercial provider (MapTiler, Stadia, …) or your own tile server in production. |
| `MAP_ATTRIBUTION` | `OpenStreetMap contributors` | Credit shown on every map; match it to the tile provider's terms. |

Location permission is requested "while in use" only: the address picker,
the nearby-therapists map, and a therapist's position while on the way to
a visit (shared with that patient until arrival, then deleted).

## Test

```sh
flutter analyze
flutter test
```

`lib/l10n/app_localizations*.dart` are generated from the `.arb` files —
run `flutter gen-l10n` after editing strings and commit the result (CI
checks it).
