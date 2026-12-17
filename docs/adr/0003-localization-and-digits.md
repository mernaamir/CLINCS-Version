# 0003 — easy_localization, Arabic digits in Arabic

Date: 2026-12-06 · Status: accepted (phase 0 decision 2)

## Context
The clinic plan asked for ARB/gen-l10n; the owner's practice is
easy_localization. The plan (§10) asks for Eastern Arabic digits in the
Arabic interface; Englizia uses Latin digits.

## Decision
easy_localization with `assets/translations/{ar,en}.json`, flat snake_case
keys, `.plural()` with real Arabic plural rules, and
`localization_test.dart` instead of compile-time key checks. Digits follow
the product: Eastern Arabic in Arabic, Latin in English, through
`AppFormat`. Input fields accept both and store Latin digits.

## Consequences
The clinic plan's ARB line was updated on 2026-12-06. A key typo is caught
by the localization test, not the compiler.
