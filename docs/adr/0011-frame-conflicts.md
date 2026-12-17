# 0011 — The frame: header, tabs, branches, status bar, notifications

Date: 2026-12-06 · Status: accepted (phase 3; developer calls, owner may
overrule)

## Context
Phase 3 builds what surrounds every screen: the header, the tab counts,
the branch picker, the branch status bar, the notifications page and the
first-login alerts sheet. UI only, on mock data. Source order: KB
behaviour → SRS wording → canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Tabs on pages opened from a tab | KB R72 / CM-MORE-01: tabs always visible; plan §5 hides them on sub-pages | Tabs stay. Notifications, clinic profile, settings and new branch are routes inside the open tab (`/today/notifications` …) |
| Where the header lives | One header for the shell, or per page | Per page (`ShellPage`): pages opened from a tab draw `NestedHeader` instead |
| Changes bar title | Canvas «ما انشرت»; SRS «ما انتشرت» | SRS wording |
| Status bar pages | Plan: every page; canvas: Today, clinic profile, delete-approved | Today now (ADR 0008 owner decision); the other two come with their pages |
| Restore a deleted branch | Canvas BranchDeleted asks in place; plan lists 11 states | Two more bar states, `restorePending` and `restoreRejected`, shown in place of "deleted" |
| Bar buttons that open later pages | Review, rejected, draft, delete requests | Open a titled placeholder in the tab (`PendingSubPage`) until phases 9–10 |
| Branch picker order | Canvas: deleted at the end | Deleted last; the rest as the API sends them |
| Switching branch | Canvas toast «صرت على …» | Sheet closes, the tab stays, the toast names the branch |
| Starting branch | Not said | First branch that is not deleted, kept in memory (D-016) |
| Bell number | R54: hidden at zero | Unread for the selected branch only |
| Tab counts | R63 | Today = appointments still to mark, Emergency = new requests, for the selected branch; hidden at zero. Mock values until phases 4 and 6 (D-017) |
| Notifications tabs | Canvas «مواعيد» / «أخرى» with counts | `SegmentedControl` gained counts, red like the tab badges |
| Reading | KB: opening marks it read | Read on tap. An emergency opens the Emergency tab; other types only mark read until their pages exist (D-020) |
| Time labels | Canvas: «قبل ٤ دقائق», «اليوم، …», «أمس، …» | Minutes within the hour (never under one), then today/yesterday with the time, then the date |
| Alerts sheet | R76, canvas NotifPermission; when exactly is not said | The first time the tabs show after sign-in while the device was never asked. «مو الحين» or closing the sheet leaves alerts off for this run |
| Alerts off | Canvas NotifDenied banner | On the notifications page while off; «افتح إعدادات الجهاز» |
| Arabic phone numbers | Plan §10: Eastern Arabic digits, phones left-to-right | Fixed `AppFormat.phone`: Arabic digit groups swapped even inside an LTR isolate; a left-to-right mark after each space keeps the order |

## Consequences
- `BranchCubit` and `NotificationsCubit` are app-wide singletons, provided
  above the router so sheets see them. They load on sign-in and reset on
  sign-out; the device's alert answer survives a sign-out.
- Real push and the OS permission need a package and backend setup: a
  mock stands in (D-018).
