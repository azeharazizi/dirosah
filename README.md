# Dirosah — Pendamping Ibadah Harian Muslim Indonesia

**Dirosah** is a cross-platform **Flutter** daily Islamic companion app tailored for Indonesian Muslims, combining accurate prayer schedules, Hijri calendar integration, Qibla direction, daily ibadah habit tracking, and an intentional spiritual planner.

## Core Modules (`lib/features/`)

- **Home (`home/`)** — Daily ibadah overview, next prayer countdown, and Hijri date display.
- **Prayer & Qibla (`prayer/`)** — Accurate location-based prayer times (`adhan` + `geolocator`), Qibla compass (`sensors_plus`), and audio playback (`audioplayers`).
- **Ibadah Habits (`habits/`)** — Daily worship habit tracker to build consistent spiritual routines.
- **Planner (`planner/`)** — Daily & weekly spiritual goal planner integrated with the Hijri calendar (`hijri`).
- **Profile (`profile/`)** — Personal preferences, calculation method settings, and progress summary.

## Tech Stack

- **Framework:** Flutter (Android, iOS, Web)
- **Packages:** `adhan`, `hijri`, `audioplayers`, `sensors_plus`, `geolocator`
- **Documentation:** Includes `Dirosah PRD.pdf`

## Run Locally

```bash
flutter pub get
flutter run
```

Build for Web:

```bash
flutter build web --release
```
