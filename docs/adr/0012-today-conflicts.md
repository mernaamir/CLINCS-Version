# 0012 — Today: the day, attendance, appointment details, cancel

Date: 2026-12-06 · Status: accepted (phase 4; developer calls, owner may
overrule)

## Context
Phase 4 builds the Today tab: today's appointments for the selected
branch, the counters and DayProgress, marking attendance with undo, the
appointment sheet (also for phone bookings), the cancel sheet and the
Attendance page. UI only, on mock data. Source order: KB behaviour → SRS
wording → canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Attendance buttons | KB «تم الحضور / لم يتم الحضور»; plan «حضر / ما حضر» | KB wording |
| DayProgress place | Canvas: above the counters | Above the counters, only while the day has work |
| Row second line | R13: doctor and speciality, never a service | «د. {doctor}، {speciality}»; names isolated so either language reads in order |
| Started, unmarked row | Canvas | Badge «تحتاج حضور» (warning) with both buttons under it |
| Upcoming row | Canvas | «مؤكد» (info) |
| Cancelled appointments | R64 | Left out of the list, counted in «ملغية اليوم» |
| Undo | R16: undo returns the appointment to confirmed | «تراجع» under a row marked in this session, and in the toast (4 s) |
| Emergency section | Canvas Today, Proto | First two new requests; «وصل / ما وصل» with toast undo; a marked request leaves Today |
| Counter colours | Canvas | Navy at zero; warning (to mark) or danger (emergencies) above zero |
| Phone bookings | No source says whether they are marked | No attendance buttons (D-023). The sheet shows «حجز بالتلفون», the note and «فتح الوقت» |
| Report «فتح» | Canvas draws the button, no target | Button left out until a target exists (D-024) |
| Cancel button | KB: the clinic can cancel a confirmed appointment | Shown for every confirmed appointment, even one already started (D-027) |
| Cancel reason | R17 | Required; the sheet cannot be dismissed by dragging |
| Branch not open | Canvas Proto | Review, approved, rejected → «المواعيد تبدأ بعد نشر الفرع.»; draft → «المواعيد تبدأ بعد الإرسال والموافقة والنشر.»; deleted → «الفرع محذوف، فما في مواعيد.» |
| Frozen branch | R44 | Keeps its booked appointments; empty text «الحجز الجديد موقوف. المواعيد المحجوزة تكمل عادي.» |
| Attendance tab count | Canvas: amber chip | Red count from `SegmentedControl`, like every other count |
| Page title | Canvas Today draws none | No «اليوم» title; the header carries the date |
| Tab counts | ADR 0011 (D-017) | Now come from Today: appointments to mark and new emergencies |
| Offline bar | Plan §8 | Phase 11 (D-021) |

## Not defined anywhere (STATUS rows)
Today's server-error text (the shared failure text is used, D-004),
what happens to unmarked appointments after midnight (D-025), what a
no-show leads to (D-026), and the «كل المواعيد» page (phase 7, D-028).

## Consequences
`AppButton` gained a `success` (green) variant for «تم الحضور».
Relative times («قبل ٤ دقائق») moved to `core/text/relative_time.dart`
and are shared by notifications and Today. `BidiIsolate.auto` isolates a
name that may be typed in either language.
