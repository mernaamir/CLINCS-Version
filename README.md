# URCLINIC Clinic App

Clinic Staff Mobile Application: the Flutter app clinic staff use to run the
day (Today, Schedule, Emergency, More). Arabic first with British English.

## Run

```powershell
flutter pub get
flutter run --dart-define-from-file=env/prod.json
```

The running app uses the clinic API for authentication and opens the Today
tab after sign-in. Today and the branch picker use the selected clinic's
data from `/bootstrap`.

## Check

```powershell
flutter analyze --fatal-infos
flutter test
```

## Docs

- `CLAUDE.md` — working rules (read first)
- `docs/STATUS.md` — where things stand, deferred items
- `docs/ARCHITECTURE.md`, `docs/PLAYBOOK.md` — how the code is built
- `docs/adr/` — decisions
- `CHANGELOG.md`
