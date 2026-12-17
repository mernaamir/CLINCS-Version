# Playbook

## Naming

| Thing | Pattern | Example |
|---|---|---|
| Feature folder | snake_case noun | `features/today/` |
| Injection | `<feature>_injection.dart`, `register<Feature>Dependencies` | `today_injection.dart` |
| Repository | `XRepository` (abstract interface class), `XRepositoryImpl` (final class) | `TodayRepository` |
| Datasources | `XRemoteDataSource`, `XFakeDataSource` | `TodayFakeDataSource` |
| Cubit / state | `XCubit`, `XState` (final class) | `TodayCubit` |
| Page | `XPage` in `presentation/<screen>/pages/` | `TodayPage` |
| Translation key | `<feature>_<what>` snake_case | `today_counter_cancelled` |
| Mock fixture | `assets/mock/<feature>/<scenario>.json` | `assets/mock/today/empty.json` |
| Canvas panel | panel name = screen name in code | "Today · loading" → `TodayPage` loading state |

## Adding a feature

1. Read the requirements (R-ids) and the canvas panels for it. List every
   state drawn.
2. Domain: entities and the repository interface.
3. Data: fake datasource with one scenario per drawn state, repository impl
   with `guard()`. Tag unconfirmed fields `ASSUMPTION(api)`.
4. Presentation: Cubit + state, page, widgets from the design system.
5. Register in `<feature>_injection.dart` and one line in `app/di.dart`.
6. Tests: repository, Cubit, `testLayouts` for each state, the plan §7 path.
7. Update STATUS (feature row, Deferred rows), docs, CHANGELOG. Commit.

## Testing rules

- No `pumpAndSettle` on screens with spinners; use `pumpUntilLocalized`.
- Every widget test that shows a screen uses `testLayouts`.
- Fixtures for API-shaped data live in `test/fixtures/api/` and mirror
  `assets/mock/`.

## Commits and PRs

`type(scope): summary` — types feat, fix, refactor, chore, docs, test, perf,
build, ci, style, revert. Scope = feature or area (`today`, `core`,
`design-system`, `clinic-app`). One logical change per commit. The PR
template lists the checks. Versions follow SemVer 0.x until the first store
release.

## Hooks

Optional: install lefthook, run `lefthook install` once at the repo root.
Pre-commit runs format and analyze for this app; commit-msg checks
Conventional Commits; pre-push runs the tests. CI runs the same gates.
