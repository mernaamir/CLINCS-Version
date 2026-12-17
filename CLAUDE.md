# URCLINIC Clinic App — working rules

Flutter app for clinic staff: Today, Schedule, Emergency, More. Arabic first
(RTL) with British English. Light mode, portrait phones only.

**Read at the start of every session:** this file, then `docs/STATUS.md`.

## Sources of truth (in this order)

1. Knowledge base `docs/Project-Knowledge-Base/01-Clinic-Mobile-App` (R1–R77): behaviour.
2. Platform SRS (CM-* requirements): wording and priority.
3. Canvas "URCLINIC Clinic App Screens" (73 panels): look and copy.
4. Clinic design plan (handoff): tokens, components, build order, acceptance.
5. Engineering practice: the owner's Englizia repo. Never its visual identity.

A conflict is recorded in STATUS (Deferred) or an ADR, never settled silently
in code.

## Never

- Invent features, business rules, copy or backend contracts.
- Add amounts/currency (R6), packages (R7, R9), roles (R30), a country clock or
  past emergencies (R56, R75), or appointment durations (R22).
- Push, merge, or open a PR without asking the owner.
- Delete or rename files outside the current change without approval.
- Remove or replace an existing dependency.
- Call `DateTime.now()` outside `core/time/clock.dart`: inject `Clock`.
- Use a raw colour outside `core/design_system`, or a physical left/right API.
- Hardcode visible text: every string is a key in `assets/translations`.

## Layers (enforced by `test/core/architecture_test.dart`)

```
lib/app/       composition: di.dart, router/, shell/. The only layer that imports features.
lib/core/      shared, imports neither app/ nor features/.
lib/features/<feature>/
  <feature>_injection.dart
  domain/       entities, repository interfaces, services (real logic only). Pure Dart.
  data/         datasources (remote + fake), models, repository impls.
  presentation/<screen>/{cubit, pages, widgets}
```

- State: Cubit only. State is a `final class` with Equatable, `copyWith` and
  a `LoadStatus`; it keeps the `Failure`. No Flutter types in a Cubit.
- Errors: repositories never throw. They return `Result<T>` through
  `guard()`; `FailureMapper` maps once; UI shows `failure.localizedMessage`.
- DI: manual get_it. Register interfaces. Cubits are factories, the rest lazy
  singletons. One `register<Feature>Dependencies(sl)` line in `app/di.dart`.
- No use case that only forwards a repository call.

## No backend yet

Run with `--dart-define-from-file=env/mock.json`. `AppConfig.isMock`
registers fake datasources that read `assets/mock/`, with one scenario per
canvas state. Every unconfirmed field carries `// ASSUMPTION(api): …` and a
row in `docs/api/`. Design gaps carry `// ASSUMPTION(design): …`. Each one
has a Deferred row in STATUS.

## Text and locale

- easy_localization. Flat snake_case keys prefixed by feature:
  `'today_counter_needs_attendance'.tr()`. Arabic plurals use `.plural()`.
- Arabic shows Eastern Arabic digits (plan §10). This differs from Englizia on
  purpose. All numbers, dates and times go through `AppFormat`.
- Kuwait time (UTC+3) for every booking date (R2). 12-hour clock with the full
  period word (R3).
- Latin fields (email, phone, links) stay LTR: `BidiIsolate.ltr`.

## Design system (`lib/core/design_system`)

`context.colors`, `context.texts` (8 tokens: display … micro), `AppSpacing`
(2/6/8/10/12/14/16/24), `AppRadius`, `AppSizes` (tap target 44), `AppMotion`
(respect reduced motion), `AppIcons` (Lucide; never import Lucide
directly, ADR 0007). Cairo ships in `assets/fonts`. Type scales with
ScreenUtil (design width 390). Every screen must survive 130% text at 320dp.

## Commands

```powershell
flutter run --dart-define-from-file=env/mock.json
flutter analyze --fatal-infos
flutter test
flutter test --tags golden --update-goldens   # after an intended visual change (ADR 0009)
flutter run -t test/gallery/main_gallery.dart   # component gallery
dart format lib test
```

## Definition of Done (per feature)

- `flutter analyze --fatal-infos` clean, `dart format` clean, tests green.
- Both translation files; no unused or missing key.
- Data layer and Cubit tested (bloc_test + mocktail).
- Every state drawn in the canvas exists: loading, empty, error, offline.
- `testLayouts` passes: ar/en × 320/390/430 × 100%/130%.
- The plan §7 acceptance path for the feature runs as an integration test.
- STATUS, docs and CHANGELOG updated in the same commit.

A main screen alone is never "done".

## Git

GitHub Flow. Branches `feat/ fix/ refactor/ chore/ docs/ test/ ci/`.
Conventional Commits with a scope, e.g. `feat(today): mark attendance`.
One logical change per commit (aim for under 400 lines). Commit after each
logical change; **never push without asking**.
