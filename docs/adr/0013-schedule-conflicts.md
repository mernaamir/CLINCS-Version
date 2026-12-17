# 0013 — Schedule: days, doctor, starts, phone booking, closed times

Date: 2026-12-06 · Status: accepted (phase 5; developer calls, owner may
overrule)

## Context
Phase 5 builds the Schedule tab: a doctor's starts for a day, booking a
caller by phone, closing a start without a booking and opening it again.
UI only, on mock data. Source order: KB behaviour → SRS wording → canvas
look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Phone booking | Canvas: a static sheet; prototype and the SlotTaken panel: a page with NestedHeader | A full page (room for the keyboard and the errors) |
| Days | KB/SRS: 14 days, then a date up to 90 days | 14 scrollable chips and a fixed «تاريخ ثاني» tile (dashed); it turns navy with the date once a later date is chosen |
| Off and leave chips | Canvas draws no word under them | No word (D-029) |
| Colour key | SRS: five kinds | «متاح، اضغطه للحجز بالتلفون», «من البرنامج», «بالتلفون», «مسكّر», «فات» |
| Day summary | Canvas | «{times}، {free} متاح»; «كل الأوقات محجوزة» when none is free |
| Off day, leave day | SRS | «الطبيب ما يداوم بهاليوم» / «الطبيب في إجازة بهاليوم», both with «اختار يوم ثاني أو طبيب ثاني.» |
| Form errors | Canvas p41 «هالخانة مطلوبة», «اختار الشهر»; SRS «التاريخ غلط…»; prototype «تاريخ الميلاد ما يكون بعد اليوم» | Empty → «هالخانة مطلوبة»; part of the birth date → «اختار اليوم/الشهر/السنة» (canvas wording extended, D-031); impossible date → SRS; future date → prototype; phone → «الرقم لازم ٨ أرقام» |
| Speciality | CM-SCHED-07 | Chips only when the doctor has more than one; otherwise the only one is used |
| Start taken first (409 `slot_taken`) | KB R69, canvas SlotTaken | Dialog. «اختار وقت ثاني» keeps name, birth date and phone for the next free start; «إلغاء» drops them. The day reloads to show the taken start |
| Closed times | Canvas and SRS CM-PHONE-01 keep «تسكير الوقت بدون حجز»; KB calls closed times legacy | Kept; the SRS notes the ambiguity (D-032) |
| Closed start | Canvas | Sheet with the note and «فتح الوقت»; toast «انفتح الوقت ورجع متاح» |
| Booked start | Canvas | Opens the Today appointment sheet with Schedule's actions (cancel, open a phone start) |
| Toasts | Canvas | «انحجز {time} لـ {name}», «انسكّر {time} بدون حجز» |
| Frozen branch | R44 keeps booked appointments; prototype shows Schedule paused | Notice «الحجز الجديد موقوف» instead of the starts (D-030) |
| Unpublished, deleted branch | Prototype | Their own notices; no doctors and no times have their own cards |
| Server error | Developer wording | «ما قدرنا نحمّل الجدول» / «صار خلل من عندنا، مو من جهازك. حاول بعد شوي.» |
| Status bar | Owner: PublishBar where the canvas draws it; the Schedule panels draw none | Not on Schedule |
| Doctor names | R67: search in either language | `LocalizedName`; initials skip «ال» |

## Not defined anywhere (STATUS rows)
Doctors and their weekly starts come from the mock until phase 8 builds
them (D-033). Today's appointments carry the doctor's name in Arabic only
in the mock (D-034).

## Consequences
- The design system gained `AppSelect`, `MonthCalendar`, public
  `FieldLabel` and `FieldError`, `AppTextField.prefixText` and
  `AppFormat.list`.
- `showAppSheet` hides the current toast, which would cover the sheet's
  buttons.
- The appointment and cancel sheets read an `AppointmentActions`
  (Today or Schedule) instead of `TodayCubit`.
- One mock store (`FakeAppointmentDataSource`) serves Today and Schedule.
  The app refreshes each one after a change in the other.
