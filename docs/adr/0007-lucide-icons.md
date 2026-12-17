# 0007 — Lucide icons through AppIcons

Date: 2026-12-06 · Status: accepted (owner, phase 1b; closes STATUS D-003)

## Context
The plan asks for one open-source line icon set with variable stroke
(1.5 for content, 1.8 for the tab bar). The canvas draws about 50 icons by
hand: 24 grid, no fill, round caps. None of them matches a library icon
path for path. The owner said the app need not copy the canvas drawings
exactly and asked for the closest package.

## Decision
Use `lucide_icons_flutter` (Lucide, same style as the canvas). It ships
weights 100–600; 300 ≈ stroke 1.55 for content and 400 = stroke 2 for the
tab bar and header controls. Each canvas icon has a semantic name in
`core/design_system/icons/app_icons.dart`. Only that file (and `main.dart`
for tree shaking) imports Lucide; the architecture test enforces it.
Directional icons use Lucide's `Dir` variants so they mirror in Arabic.

## Consequences
No SVG files and no `flutter_svg`. The hand-drawn tab icons are gone; the
whole app now has one icon style. Icons differ slightly in shape from the
canvas. Only the glyphs in use ship in release builds.
