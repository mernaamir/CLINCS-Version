# 0014 — Emergency: the 24/7 switch and today's requests

Date: 2026-12-06 · Status: accepted (phase 6; developer calls, owner may
overrule)

## Context
Phase 6 builds the Emergency tab: the branch's «طوارئ ٢٤/٧» switch and
today's emergency requests (R57, R71, CM-EMRG-01/02, canvas Emergency
and EmergencyOff). UI only, on mock data. Source order: KB behaviour →
SRS wording → canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Switch | R57/R71: a draft until «حدّث وانشر»; canvas: red track when on | `AppSwitch` with the danger colour; saved at once on the branch as a draft |
| Switch state in words | Canvas Emergency | «مفعّلة: تطلع للمرضى» / «موقوفة: ما تطلع للمرضى»; while unpublished «مفعّلة، وتطلع للمرضى بعد النشر» / «موقوفة، وتختفي عن المرضى بعد النشر» (warning) |
| Where «حدّث وانشر» shows | Canvas Emergency draws the bar above the page; KB R62 lists «الطوارئ · موقوفة» | The branch status bar on Emergency, as on Today. The owner's rule "PublishBar where the canvas draws it" now covers Today, Emergency, the clinic profile and delete-approved |
| Switching back | Canvas: the bar shows only while the switch differs from what patients see | Switching back clears the bar unless other edits wait |
| Requests | R56, R71: today only, newest first | One list, the same one Today uses, so the tab count, Today and Emergency always agree |
| Row | R57, R14, canvas | «طلب #{n}، {time}» (clock time, not relative as on Today), the patient, «تابع لصاحب الحساب: …» for a dependant, the holder's number, a badge «جديد / وصل / ما وصل» |
| New request | Canvas | «وصل» and «ما وصل» side by side |
| Marked request | Canvas: «تراجع» on every marked request | «تراجع» under any marked request of today, and in the toast (4 s); undo returns it to «جديد» |
| Toasts | Canvas Emergency | «تم تسجيل وصول {name}، وتحدّثت بطاقته عند المريض», «تم تسجيل عدم وصول {name}» |
| Summary | Canvas | «{n} طلب، {m} جديد» («طلب» for every count, as drawn) |
| Empty | Canvas EmergencyOff, SRS | «ما في طلبات طوارئ اليوم»; when patients can't see the service, also «الخدمة موقوفة، فالمرضى ما يقدرون يرسلون طلبات…» |
| Past days | R56, R75 | Not in the app; the note «طلبات الأيام اللي قبل في موقع العيادات.» under the list |
| New-row tint | Canvas #FFFBFB | Left out: not a token, and the red «جديد» badge carries the state |
| Switch size | Canvas 52×30 here, 48×28 in WeekTimes | One size (48×28) for every switch |
| Loading, error | Not drawn | Skeleton; the shared failure text with «حاول مرة ثانية» (D-004) |

## Not defined anywhere (STATUS rows)
The switch on a branch not open to patients (D-035), and requests that
arrive while the page is open (D-036). An admin change to the switch is
immediate and arrives as an «أخرى» notification; the mock does not send
one.

## Consequences
- `AppSwitch` moved out of WeekTimes into the design system.
- `Branch` carries `emergencyOn` and `emergencyLive`; `BranchCubit`
  saves the switch, and publishing makes it live.
- `EmergencyPage` takes its data from the shell (`ShellEmergencyPage`),
  which reads Today's requests and the selected branch.
