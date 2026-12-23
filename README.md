# Bunkd

**Know how many classes you can safely skip.**

Bunkd is an offline-first attendance tracker for college students, built with Flutter. Set a target (like 75%), mark each class Present, Absent or Cancelled, and the app tells you how many classes you can still miss, or how many you must attend to recover.

Everything lives on the phone. No account, no internet needed.

## Screenshots

<p align="center">
  <img src="docs/screenshots/today.png" width="180" height="360" alt="Today" />
  <img src="docs/screenshots/timetable.png" width="180" height="360" alt="Timetable" />
  <img src="docs/screenshots/calendar.png" width="180" height="360" alt="Calendar" />
  <img src="docs/screenshots/subjects.png" width="180" height="360" alt="Subjects" />
  <img src="docs/screenshots/settings.png" width="180" height="360" alt="Settings" />
</p>


## Features

- **Subjects** with their own attendance target (50% to 95%)
- **Weekly timetable** with a Mon to Sun strip showing each day's class count
- **Today**: mark each class Present, Absent or Cancelled, with haptic feedback. Tap again to undo.
- **Live stats**: overall and per-subject attended, missed, cancelled and total
- **Advice with a traffic light**: "You can skip 4 classes" (green), "Don't miss the next class" (orange), "Attend the next 12 classes to recover" (red)
- **Edit window**: attendance can only be changed within the current week, which keeps the numbers honest
- **Calendar**: month grid with a colored dot per day (all present, mixed, all absent, cancelled). Past weeks are read-only, and days in the current week jump straight to Today for editing.
- **Settings**: light, dark or system theme, default target for new subjects, version footer
- **Backup and restore**: export everything to a JSON file (save to the phone or share), and restore it later. The file is fully validated before anything is replaced.

## Tech stack

| Area | Choice |
|---|---|
| UI | Flutter (Material 3 app with Cupertino widgets, iOS-first design) |
| State management | `flutter_bloc` (Bloc and Cubit-style events and states), `equatable` |
| Architecture | MVVM + Clean Architecture, feature-first |
| Dependency injection | `get_it` |
| Navigation | `go_router` (stateful shell, adaptive tab bar and side rail) |
| Local database | Drift (SQLite), with migrations and foreign keys |
| Preferences | `shared_preferences` (async API) |
| Reactive streams | `rxdart` (`combineLatest`, `BehaviorSubject`) |
| Backup | `share_plus`, `file_picker`, `file_selector`, `path_provider` |

## Architecture

Three layers, with dependencies pointing inward:

```
Presentation  ──▶  Domain  ◀──  Data
(pages, Blocs)    (entities,    (Drift tables,
                   rules,        mappers,
                   use cases)    repositories)
```

- **Domain** is plain Dart: entities, repository contracts, validators and use cases. It knows nothing about Flutter, Drift or Bloc.
- **Data** implements those contracts with Drift and `shared_preferences`.
- **Presentation** holds the Blocs (the ViewModels) and widgets. A Bloc calls use cases and never touches a repository directly.

Because screens depend only on contracts, the storage can be swapped (for example, adding a cloud source later) without touching a Bloc or a page.

```
lib/
  core/           di, router, theme, database, errors, utils, shared widgets
  features/
    subjects/     domain · data · presentation
    timetable/    domain · data · presentation
    attendance/   domain · data          (records, stats, week rule)
    today/        presentation
    calendar/     presentation
    settings/     domain · data · presentation
    backup/       domain · data · presentation
```

## Design decisions

- **Records, not counters.** Each mark is one record (subject, class, date, status). Percentages are computed from the records, so editing or undoing can never leave the numbers out of sync.
- **Exact integer maths.** The skip and recovery counts use whole-number arithmetic, so a day exactly at 75% is never off by one class.
  `canSkip = floor(attended × 100 / target) − held`
  `mustAttend = ceil((target × held − 100 × attended) / (100 − target))`
- **Cancelled classes count for nothing**, in either direction.
- **One source for each rule.** The week rule (`EditWindow`), validators and date helpers each live in a single place and are enforced in use cases, not just in the UI.
- **Offline-first.** The local database is the source of truth. Restore replaces data in a single all-or-nothing transaction, after validating every field, id and cross-reference in the file.
- **Dates stored as text** (`2026-12-08`), so time zones can never shift a day.
- **Database rules do the cleanup.** Deleting a subject cascades to its classes and marks. Deleting a class keeps past marks. One mark per class per day is enforced by a unique key.

## Getting started

```bash
flutter pub get
dart run build_runner build      # generates the Drift code
flutter run
```

Requires a recent stable Flutter. If you add or change a Drift table, bump `schemaVersion`, add a migration step, and run the build runner again.

### Release build (Android)

1. Create a keystore and an `android/key.properties` file (both are git-ignored).
2. Raise the number after `+` in `version:` in `pubspec.yaml` for every build.
3. `flutter build apk --release`

The version and build number are shown at the bottom of Settings, so you can confirm which build is installed.

## Status

- Tested on Android. The UI follows iOS conventions, but it hasn't been built or tested on iOS yet.
- Automated tests are not written yet. The attendance calculator and the week rule are the first planned targets.

## Roadmap

- [ ] Unit tests for the calculator, edit window and validators
- [ ] Google Play internal testing
- [ ] Optional cloud sync (Cognito, API Gateway and Lambda, DynamoDB) as a paid feature
- [ ] Android-specific styling pass

## Author

Built by Ivan Niku.
