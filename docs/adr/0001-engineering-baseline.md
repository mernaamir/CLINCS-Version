# 0001 — Engineering baseline follows Englizia

Date: 2026-12-06 · Status: accepted (phase 0 decisions 4, 11)

## Context
The engineering ZIP held planning docs for another project and no code. The
owner pointed to Englizia (github.com/Yaman-Diab/Englizia) as the way they
work.

## Decision
Use Englizia's practice: feature-first layers (app/core/features), Cubit
only, `Result<T>` + `guard()` + sealed `Failure`, manual get_it per feature,
go_router, strict lints with `--fatal-infos`, architecture/localization/DI
tests, Markdown docs. Same package versions as Englizia. Never its visual
identity: URCLINIC tokens, Cairo, light mode only.

## Consequences
Repositories never throw; every screen state carries a `Failure`. New
features follow `docs/PLAYBOOK.md`.
