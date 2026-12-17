# 0009 — Golden tests with alchemist

Date: 2026-12-06 · Status: accepted (phase 1b; owner delegated the choice)

## Context
The design system needs a visual check that every component still looks
as drawn, in Arabic and English. Text renders differently on Windows,
macOS and the Linux CI runner, so pixel goldens of real text fail across
machines.

## Decision
- alchemist (dev dependency) draws each gallery section
  (`test/gallery/component_gallery.dart`) at the canvas width, 390, once
  per language: `test/goldens/design_system_golden_test.dart`.
- **CI goldens** (`goldens/ci/`) draw text as blocks. They run on every
  machine and in GitHub CI, and catch layout, colour and spacing changes.
- **Platform goldens** (`goldens/windows/`) draw real Cairo text for
  review. They run only on Windows and never in CI (`CI` set), in
  `test/flutter_test_config.dart`.
- Type is fixed to the canvas size (`ScreenUtil.configure`), not the
  golden surface.
- easy_localization keeps one global translation table, so each language
  is its own file.
- The gallery lives under `test/`, outside `lib/`, so no build ships it
  and its dummy text stays out of the app's text rules.

## Consequences
After an intended visual change: `flutter test --tags golden
--update-goldens`, then look at the changed images before committing.
A reviewer opens `goldens/windows/` to see the change with real text.
