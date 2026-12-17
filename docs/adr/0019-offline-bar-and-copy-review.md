# 0019 — Offline bar and English copy review

Date: 2026-12-12 · Status: accepted (phase 11; developer calls, owner may
overrule)

## Context
Phase 11 is hardening. The documents tie two items to it: the offline bar
(plan §8, D-021) and the client's review of the English copy (D-008, plan
Q5). No other phase 11 scope is written, so no feature was added.

## Decisions
- `ConnectivityMonitor` (core) is the one seam to the network state; only
  `MockConnectivityMonitor` exists, always online, with `setOnline` for
  tests. `ConnectivityCubit` (a `bool`) feeds `TabShell`.
- `OfflineBar` is a thin warning strip above the tab bar with the existing
  `error_network` string. It takes no taps, is a live region for screen
  readers, and the screens under it keep what they have.
- `docs/EN_COPY_REVIEW.md` lists every key with its Arabic and English,
  grouped by feature, so the client can review `en.json` in one place.

## Conflicts
- Plan §8 names the state but not its copy, position or what happens when
  the connection returns (D-067). A real monitor needs a package, which is
  not added without approval (D-066).

## Consequences
- `setupCoreDependencies` registers the monitor and the cubit; the shell
  test fakes register the same.

## Update — real monitor
The owner approved `connectivity_plus` (highest-ranked connectivity plugin:
160/160 pub points, 4,100+ likes, 5M downloads a month, published by
fluttercommunity.dev). `DeviceConnectivityMonitor` is registered in every
environment, mock data included, because the phone's network does not
depend on the backend. It starts online and stays online if the platform
gives no answer. It reports connected interfaces, not reachability (D-068).
