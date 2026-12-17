# 0002 — Build on mock data until an API contract exists

Date: 2026-12-06 · Status: accepted (phase 0 decision 1)

## Context
No backend, API contract, event schema or storage limits exist; the
knowledge base says so explicitly.

## Decision
`env/mock.json` + `AppConfig.isMock` register fake datasources reading
`assets/mock/`, one scenario per canvas state. Every unconfirmed field is
tagged `ASSUMPTION(api)` and listed in `docs/api/`. Each feature keeps a
Deferred row in STATUS until its endpoint is confirmed.

## Consequences
All screens and states can be built and tested now. Connecting the server
swaps the datasource only. The mock shapes are assumptions, not a contract.
