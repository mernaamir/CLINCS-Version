# 0016 — Specialities, doctors, times and leave

Date: 2026-12-07 · Status: accepted (phase 8; developer calls, owner may
overrule)

## Context
Phase 8 builds «التخصصات والأطباء» (R23–R26, R40, CM-DOC-01…09) and
«أوقات المواعيد» with leave (R21, R22). UI only, on mock data. Source
order: KB behaviour → SRS wording → canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Specialities | Canvas Doctors, R25, CM-DOC-09 | A card per speciality: name, «{doctors} · {services}», opens and closes; the first is open on arrival. Names in both languages, written by the clinic; a repeated name is allowed |
| Services | R25 | Bilingual name only; added with «+ إضافة خدمة», deleted with the «×» on its tag. Deleting one also takes it off every doctor who gave it |
| Doctors in a speciality | R23, canvas | «+ إضافة طبيب هني» links an existing doctor (same profile and times, own services here) or opens the form for a new one. «شيل من التخصص» works while the doctor has another speciality |
| Deleting a speciality | Canvas (CM-DOC-02 conflict below) | Disabled with «انقل أطباءه أو شيلهم أول» while doctors remain; an empty one asks first, then goes |
| Deleting a doctor | R40, CM-DOC-05, canvas DeleteDoctor | The upcoming bookings come first, each cancelled alone or all at once, with a reason that is required; «حذف الطبيب» works once the list is empty. With no booking it is a simple confirmation in the same sheet |
| The doctor form | CM-DOC-03/04, R24, R26, R53 | Photo, identity (names, gender, titles), services per speciality, «عرّف بنفسك» in both languages, optional Instagram, certificates (names only, no file) and the weekly starts. Save checks names, gender, both titles, both bios and both names of each certificate added; whitespace counts as empty. «د.» is added by the app |
| Photo | Canvas | «رفع صورة» is disabled with its reason: it needs an image package (D-046) |
| Weekly starts | R21, R22 | Exact starts, every quarter hour, no duration; a day off shows none. «نسخ أوقات الأحد لكل الأيام» copies to working days only, without asking |
| Booked starts | SRS (booked times) | A start that carries an upcoming booking on that weekday can't be changed or deleted, its day can't be switched off, and copying Sunday is refused if it would drop one; a toast says to cancel with a reason first |
| Drafts and removals | R71, canvas intro | Additions and edits (speciality, service, link, doctor, week, leave) wait for «حدّث وانشر» and mark the branch changed. Removals (service, unlink, doctor) are immediate (D-043, D-048) |
| Times page | Canvas Times | One doctor at a time from cards side by side; the card says the speciality, or «تخصصين» / «{n} تخصصات». Each week edit is saved at once |
| On leave today | Canvas Times | «الطبيب في إجازة لين {date}» when a leave covers today |
| Leave | R21, SRS, canvas Times | From one date to another, both included; the same date is one day («{date} · ما يداوم»). Each row shows «حجز من البرنامج: n · حجز بالتلفون: n» and «المواعيد», or «بلا مواعيد». The trash icon deletes it and the days get their weekly starts back |
| Adding leave | Canvas LeaveSheet | «من» and «إلى» are required; «إلى» never comes before «من». The bookings on those days are listed by how they were made. «إلغاء مواعيدهم» asks for the reason, then cancels the app bookings together; phone bookings stay («العيادة تتواصل معاهم بنفسها.»). The leave saves either way |
| After cancelling in the sheet | Canvas | The alert updates in place; no toast, which would cover «+ إضافة إجازة» |
| How far ahead | Not defined | 90 days, the reach of «كل المواعيد» (D-049) |
| Phone numbers | Canvas masks «····» | Shown in full, on their own line, so the clinic can call (D-047) |
| Feminine copy | Not drawn | Lines about a female doctor use the feminine form («عندها …», «الطبيبة في إجازة …») |
| Toasts and confirmations | Not drawn | Developer copy, past tense, naming the thing («انضاف التخصص «…»», «انحذفت الإجازة»); certificates are numbered «الشهادة {n}» (D-044) |

## Conflicts
- **Copy Sunday:** one SRS row says «مع تأكيد»; the KB and the canvas copy
  at once. Built without asking (KB first).
- **Deleting a speciality with doctors:** CM-DOC-02 shows a message on
  tap; the canvas disables the button with a note under it. Built as the
  canvas.
- **Unlinking, deleting a service or a leave:** no source asks for a
  confirmation; they act at once (D-045).

## Not defined anywhere (STATUS rows)
D-043 … D-049.

## Consequences
- The catalogue (`Speciality`, `Service`, `Membership`, `DoctorProfile`,
  `Week`, `Leave`) and `CatalogueRepository` live in
  `features/appointments`, on the same mock store as Today and Schedule,
  so Schedule shows a saved change at once and leave days are closed.
- `features/doctors` holds four screens: the list, the doctor form,
  deleting a doctor and the times page, with `WeekEditor`, the time
  sheet and `WeekGuard` shared by the form and the times page.
- `BranchCubit.markChanged()` flags the branch for the status bar until
  the server reports drafts itself.
- A change in the catalogue or the times reloads Today, Schedule,
  Patients, All appointments and the other catalogue page.
