# 0005 — Tabs as a StatefulShellRoute

Date: 2026-12-06 · Status: accepted (phase 0 decision 13)

## Context
Englizia uses plain tab routes (its D-084 is still open). Clinic staff move
between Today and Emergency all day.

## Decision
The four tabs are branches of one `StatefulShellRoute.indexedStack`. Tapping
the active tab returns it to its first page.

## Consequences
Each tab keeps its stack and scroll. The answer may also settle Englizia's
D-084.
