# 0018 — Settings, new branch and branch requests

Date: 2026-12-12 · Status: accepted (phase 10; developer calls, owner may
overrule)

## Context
Phase 10 builds «الإعدادات» (clinic name, email, password, freeze, delete,
sign out), «فرع جديد» with its three steps and «إرسال للمراجعة» (R37–R39,
R44, R52). UI only, on mock data. Source order: KB behaviour → SRS wording
→ canvas look and copy → plan tokens.

## Decisions
- **Requests.** The delete (and the unfreeze and restore of earlier
  phases) stay on `Branch.request`, which also draws the status bar. The
  freeze has its own track, `Branch.freeze` (`none`, `pending`, `rejected`)
  with its own day, because the canvas shows a refused freeze and a refused
  delete together and the branch keeps working while the admin decides
  (R44, R52). Each request can be open once; sending it again after a
  refusal is allowed. A delete the admin approved shows the visits left and
  the last one, and can still be cancelled.
- **Last branch.** Deleting the clinic's last branch asks for an
  acknowledgement first (it deletes the account, as the canvas copy says).
- **Password.** `changePassword` answers `422 password_invalid` with
  `field_codes {current: [wrong]}`. Never 401: that would end the session.
  No length or character rule is written anywhere (D-014).
- **New branch.** The page reuses the profile form (`BranchDataSection`)
  and `ProfileCubit` in a blank mode (`startNew`, `save(create:)`), so the
  first save creates the draft branch, selects it and keeps its id for a
  retry. Steps 2 and 3 unlock as the canvas says (speciality plus a doctor,
  then every doctor with a start). «إرسال للمراجعة» is locked until all
  three are done and runs the publish check without the hours (D-063).
- **Mock store.** A branch the store has nothing for starts empty and keeps
  what the clinic adds, so a new branch works on every page.

## Conflicts
- **Hours on a new branch:** R53 asks for hours before publishing; the
  canvas NewBranch leaves them to «ملف العيادة» after the first save. Built
  as the canvas for save and review; publishing still asks (D-063).
- **Email change:** the canvas draws the button, no flow exists. Disabled
  with its reason (D-059).

## Not defined anywhere (STATUS rows)
D-059 … D-065.

## Consequences
- `features/settings` and `features/new_branch` are new; their routes are
  wired in `app/shell`. `PendingSubPage` is no longer used by any route.
- `ProfileRepository.blank()` and `save(requireHours:)`,
  `PublishCheck.gaps(requireHours:)`, `AuthRepository.changePassword`,
  `BranchRepository` requests, rename, create and `sendForReview` are new.
