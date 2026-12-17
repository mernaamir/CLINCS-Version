# Architecture

Feature-first Clean Architecture, sized to the app: no layer that only
forwards calls. Taken from the owner's Englizia practice (ADR 0001).

## Layers

| Layer | Holds | May import |
|---|---|---|
| `app/` | DI root, router, shell | core, features |
| `core/` | config, design system, errors, result, l10n, time, text, state, logging, di | core only |
| `features/<f>/domain` | entities, repository interfaces, services | core (no Flutter) |
| `features/<f>/data` | datasources (remote + fake), models, repository impls | domain, core |
| `features/<f>/presentation` | Cubits, pages, widgets per screen | domain, core |

`test/core/architecture_test.dart` enforces the arrows, pure-Dart domain,
no raw colours outside the design system, directional layout, and the
`Clock` rule.

## Data flow

```
Page → Cubit → Repository (interface, domain)
                  ↓
           RepositoryImpl (data) ── guard() ──► Result<T>
                  ↓
           DataSource: Fake (mock env, assets/mock) | Remote (later)
```

- A datasource throws `AppException` (`NetworkException`, `ApiException`).
- `guard()` catches once, `FailureMapper` maps to a sealed `Failure`.
- The Cubit switches on `Ok`/`Err` and keeps the `Failure` in its state.
- The page shows `failure.localizedMessage` (`core/l10n/failure_l10n.dart`).

## Environments

`--dart-define-from-file=env/<env>.json`. `AppConfig.validate()` fails fast
when `APP_ENV` is missing. Only `mock` exists until the API contract does
(STATUS D-001). In mock mode each feature's injection file registers its
fake datasource.

## Routing

go_router. The four tabs are branches of one `StatefulShellRoute.indexedStack`
(ADR 0005), so each tab keeps its stack and scroll. `TabSwitcher` animates the
switch (plan §9) and keeps every branch alive. Nested pages open above
the tab and go back to the screen that opened them. Changing branch never
changes the current tab (R29, R61). Access control (`route_policies.dart`)
arrives with auth (STATUS D-002).

## Time and formatting

`Clock` (`core/time/clock.dart`) is the only source of "now", Kuwait wall
time (R2). `AppFormat` formats numbers, dates, 12-hour times and phones in
the interface language: Eastern Arabic digits in Arabic (ADR 0003).

## Design system

Tokens come from the clinic design plan §3 and the canvas:
`AppPalette` (raw, design system only) → `AppSemanticColors` and
`AppTextStyles` ThemeExtensions → `context.colors` / `context.texts`.
`AppTheme.light()` is the only theme. Cairo is bundled; google_fonts never
fetches at runtime. Type sizes use ScreenUtil `.sp` on a 390-wide design
(ADR 0004).

## Testing

- `test/core/architecture_test.dart`: layer and layout rules.
- `test/localization/localization_test.dart`: same keys in ar/en, no unused
  or missing key, no hardcoded visible text, plural forms valid.
- `test/di/di_test.dart`: `configureDependencies()` resolves everything.
- `test/helpers/pump_app.dart`: `testLayouts` runs a test for ar/en ×
  320/390/430 dp × 100%/130% text.
- Cubits: bloc_test + mocktail. Repositories: against fake datasources.
