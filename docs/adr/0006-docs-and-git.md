# 0006 — Markdown docs, commit per logical change

Date: 2026-12-06 · Status: accepted (phase 0 decisions 6, 7)

## Context
The kickoff brief asked for five DOCX documents; Englizia keeps English
Markdown in the repo and forbids append-only logs. URCLINIC had a rule of no
commits without an explicit ask.

## Decision
Markdown in the repo is the source of truth: CLAUDE.md, docs/STATUS.md,
ARCHITECTURE.md, PLAYBOOK.md, ADRs, docs/api, CHANGELOG. DOCX is exported on
request, never edited by hand. Brief mapping: PROJECT_CONTEXT → CLAUDE.md +
README; ARCHITECTURE_GUIDE → ARCHITECTURE + PLAYBOOK; IMPLEMENTATION_ROADMAP
→ STATUS; DEVELOPMENT_LOG → CHANGELOG + git history; DECISIONS_AND_ISSUES →
ADRs + STATUS Deferred + docs/api.

GitHub Flow with Conventional Commits. Commit after each logical change on
the feature branch; never push, merge or open a PR without asking.

## Consequences
Docs change in the same commit as the code they describe. Old decisions are
superseded by a new ADR, not edited.
