# 0004 — ScreenUtil type scaling, gated at 130% text

Date: 2026-12-06 · Status: accepted (phase 0 decision 3)

## Context
Englizia scales type with `.sp`. The plan requires screens to survive 130%
system text without clipping (§11). `.sp` adds screen-width scaling on top
of system scaling, which raises the clipping risk on wide phones.

## Decision
Use flutter_screenutil with design size 390×844 (canvas width) and
`minTextAdapt: true`. `testLayouts` runs every screen at 320, 390 and 430 dp
with 100% and 130% text; a failure blocks the feature.

## Consequences
Type matches the canvas on a 390 phone and grows on larger ones. Sizes that
must not scale (tap targets, icons) stay plain numbers in `AppSizes`.
