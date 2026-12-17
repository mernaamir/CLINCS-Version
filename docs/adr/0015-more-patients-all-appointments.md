# 0015 — More, Patients and All appointments

Date: 2026-12-07 · Status: accepted (phase 7; developer calls, owner may
overrule)

## Context
Phase 7 builds «المزيد», «المرضى» (R58) and «كل المواعيد» (R12,
CM-APPT-08a; Attendance is phase 4). UI only, on mock data. Source order:
KB behaviour → SRS wording → canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| More rows | Canvas More; prototype copy | Attendance, Patients, All appointments, Specialities & doctors, Appointment times, Clinic profile, Offers, Settings; each with its icon tile, title, description and a chevron; the badge on Attendance is Today's count (warning tone) |
| Language, log out | Canvas More | «اللغة» with «العربية» / «English» (selected navy, white text); a red «تسجيل الخروج» row ends the session and the router returns to sign-in |
| Pages phase 8 builds | — | Doctors, times and offers open the title-only page with a way back; clinic profile and settings use the existing routes |
| Pages inside the tab | KB R72 | Attendance, Patients and All appointments open under the More tab as well as under Today, so the tab bar stays |
| Who is a patient | R58, R14 | Only people who booked through the app; callers by phone are not patients. One row per name, birth date and phone. A dependant keeps the account holder's number (R14) and «تابع/تابعة لـ {holder} ({relation})» |
| Count and last appointment | Canvas Patients | Every booking counts, cancelled included; «آخر موعد» is the latest start (D-037) |
| Search | R58 | By name (case-insensitive) or phone, in either digit set; «مسح البحث» in the box and in the no-match panel |
| Sort | Canvas «مرتبين بالاسم» | By name |
| Gender | R58 | `Gender` on the appointment; the canvas draws it on the card |
| All appointments, one day | Canvas AllAppointments, R12 | Rows are the times any doctor has, columns the doctors; the time column stays while the doctors scroll sideways; a cell is «—», «متاح», a status-coloured chip, «مسكّر» or «فات»; a cancelled booking is struck out in red under its freed time |
| Count | Canvas «٨ حجوزات · الملغية ما تنحسب» | Cancelled bookings are not counted (R12) |
| Colour key | Canvas legend of seven | The seven, plus «مسكّر» and «فات» (D-038) |
| Closed times | Canvas link «الأوقات المسكّرة (n)» | The link opens a list of the day's closed times; each opens the Schedule closed-time sheet with «فتح الوقت» (D-039) |
| Range | Canvas, R12 | «من» defaults to the open day and «إلى» to a week on; a card per day, a row per appointment (time, patient, «د. {doctor}، {speciality}», status), cancelled struck out |
| Range summary | Canvas «٦ حجوزات في ٣ أيام» | Days are those that hold a counted booking |
| Wrong range | Canvas | Red edge and «لازم يكون بعد «من»» under «إلى», and the panel «صحّح الفترة عشان تطلع المواعيد»; the same day is valid |
| Filters | Canvas | Speciality and doctor, each with «كل …». The speciality keeps the doctors who have it; picking one that the chosen doctor lacks clears the doctor (D-040) |
| Day arrows | Canvas | The start-side arrow goes a day back, the end-side one a day on, in both languages; the date opens the calendar |
| How far back and on | Not defined | 90 days each way from today (D-037) |
| Empty | Not drawn | «ما في مواعيد بهاليوم» / «ما في مواعيد بهالفترة» (D-041) |
| Cells and rows | Not drawn | Read only; tapping a booking does nothing (D-042) |

## Not defined anywhere (STATUS rows)
D-037 … D-042.

## Consequences
- `Patient`, `Timetable` and their repositories live in
  `features/appointments`, on the same mock store as Today and Schedule.
  Each page lives in its own feature (`patients`, `all_appointments`,
  `more`).
- The design system gained `AppSearchField`, an optional caption on
  `AppSelect`, `StatusTone.colors`, and five icons.
- `latinDigits` moved to `core/text` and is shared by the phone booking
  and the patient search.
- The app refreshes Patients and All appointments after a change in
  Today or Schedule, and Today and Schedule after a closed time is
  opened.
