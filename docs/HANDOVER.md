# Handover

Where the clinic app stands after phase 12. Current state lives in `STATUS.md`; this file is the entry point for the next person.

## What is built
Every screen the canvas draws, on mock data (no backend yet, D-001): sign-in and registration, Today, Schedule with phone booking, Emergency, More (patients, all appointments), specialities, doctors, times and leave, clinic profile, publishing, offers and ad requests, Settings, new branch and branch requests, notifications, and the offline bar. Arabic first (RTL) with English.

## Run and check
```powershell
flutter run --dart-define-from-file=env/mock.json
flutter analyze --fatal-infos
flutter test
flutter test --tags golden --update-goldens   # after an intended visual change
flutter run -t test/gallery/main_gallery.dart  # component gallery
```
The mock account's credentials are in `assets/mock/auth.json`.

## Where things are written down
- `CLAUDE.md`: working rules and layers.
- `docs/adr/0001…0019`: decisions and conflicts between sources.
- `docs/api/`: every field the mock assumes, per feature (`ASSUMPTION(api)` in code).
- `docs/EN_COPY_REVIEW.md`: every string in both languages, for the client's English review (D-008).
- `docs/STATUS.md`: the Deferred table.

## What is still open
Each item is a Deferred row in `STATUS.md`, grouped here by who has to act.

### Owner decides or approves (31)

- **D-014** No resend cooldown, reset-link landing page, password rules or attempt limit — _Owner or designer decides_
- **D-016** Selected branch kept in memory; starts on the first branch that is not deleted — _Owner decides_
- **D-018** Receiving push (device token, delivery) is not built; the alerts permission is real — _The API contract and a Firebase project arrive_
- **D-020** Tapping a notification marks it read; only an emergency also opens Emergency — _Owner names a destination per notification type_
- **D-023** Phone bookings get no attendance buttons — _Owner decides_
- **D-025** Unmarked appointments after midnight; marking earlier days — _Owner decides_
- **D-026** What a no-show leads to (patient, counts) — _Owner decides_
- **D-027** Cancel is offered for a confirmed appointment that already started — _Owner confirms_
- **D-030** A frozen branch's Schedule shows «الحجز الجديد موقوف» instead of its starts — _Owner confirms_
- **D-032** «تسكير الوقت بدون حجز» kept — _Owner decides_
- **D-035** The emergency switch works the same for a branch not open to patients (review, draft, frozen, deleted) — _Owner decides_
- **D-037** Patients count every booking, cancelled included; «آخر موعد» is the latest start; All appointments reaches 90 days each way — _Owner decides_
- **D-040** A speciality filter keeps the doctors who have it and clears a doctor who lacks it; the list matches the appointment's speciality — _Owner decides_
- **D-042** Cells and rows in All appointments are read only — _Owner decides_
- **D-045** Unlinking a doctor, deleting a service and deleting a leave act at once without a confirmation — _Owner decides_
- **D-046** «رفع صورة» is disabled with its reason — _Owner approves a package_
- **D-047** Phone numbers show in full in «حذف الطبيب» and the leave sheet — _Owner decides_
- **D-048** Adding or deleting a leave waits for «حدّث وانشر» like the week — _Owner decides_
- **D-049** Leave can be set up to 90 days ahead — _Owner decides_
- **D-052** Logo selection and upload are connected. The remaining photo upload controls are disabled — _Backend confirms image limits (Q-35)_
- **D-055** Offer and ad dates can be picked up to a year ahead — _Owner decides_
- **D-056** «اطلب عن طريق الواتساب أو الإيميل» is disabled with its reason — _Owner approves a package and gives the contacts_
- **D-057** «حفظ» saves the profile as a draft; leaving the page drops what was not saved — _Owner decides_
- **D-058** Pausing, resuming and deleting an offer act at once without a confirmation, and are drafts; an ended offer can only be deleted — _Owner decides_
- **D-059** «تغيير» of the email in Settings is disabled with its reason — _Owner decides_
- **D-060** A freeze and a delete are separate requests: each can be open once, both together (R52); only a published branch can be frozen — _Owner confirms_
- **D-063** A new branch's first save does not ask for opening hours, and «إرسال للمراجعة» does not either; «حدّث وانشر» still does (R53) — _Owner confirms_
- **D-065** Renaming the clinic applies at once and is not a draft — _Owner confirms_
- **D-068** The bar says a network is connected, not that the internet is reachable: a Wi-Fi with no uplink shows no bar, and a request that fails still shows `NetworkFailure` on its screen — _Owner decides if a real probe is wanted_
- **D-069** The plugin cannot tell «never asked» from «denied once»; the first-login sheet may ask again after a first refusal on Android — _Owner decides if the sheet must remember it asked_

### Designer decides or supplies (14)

- **D-004** Not-found, validation and unknown failures reuse the server-error text — _Designer supplies copy_
- **D-011** `common_loading` ("جاري التحميل") is screen-reader text the canvas does not draw — _Designer confirms the wording_
- **D-013** Email already registered shows the shared failure text — _Designer supplies copy_
- **D-019** Not drawn: notification types beyond the seven, older days in «أخرى» (shown after today with no heading), empty-state message, badge cap, very long names — _Designer supplies_
- **D-024** The report «فتح» button is left out — _The report viewer is designed_
- **D-029** Off and leave days show no word under their strip chip — _Designer confirms_
- **D-031** Part of a birth date gives «اختار اليوم / الشهر / السنة» — _Designer confirms_
- **D-038** The colour key adds «مسكّر» and «فات» to the canvas's seven — _Designer confirms_
- **D-039** «الأوقات المسكّرة (n)» opens a list of the day's closed times, each opening the Schedule sheet with «فتح الوقت» — _Designer confirms_
- **D-041** «ما في مواعيد بهاليوم» and «ما في مواعيد بهالفترة» — _Designer supplies copy_
- **D-044** Toasts, confirmations and feminine lines the canvas does not draw are developer copy; certificates are numbered «الشهادة {n}» — _Designer supplies copy_
- **D-054** A refused publish answers `422 branch_incomplete` with the field codes; the list's wording for the phone, the hours, the speciality and the doctors, the field errors, the period sheets («بداية الفترة · {day}») and the toasts are developer copy — _Designer supplies copy; the API contract arrives_
- **D-062** Errors, toasts, confirm sheets and the in-between texts of the new-branch steps in Settings and «فرع جديد» are developer copy — _Designer supplies copy_
- **D-067** The offline bar sits above the tab bar and has the one line «ما في اتصال بالإنترنت»; nothing reloads when the connection returns — _Designer decides_

### Waits for the backend or the API contract (9)

- **D-001** Only `env/mock.json`; no ApiClient, Dio, dev/staging/prod — _The API contract arrives_
- **D-012** Session kept in memory only; length and expiry unknown — _The API contract arrives_
- **D-034** Today's mock appointments carry the doctor's name in Arabic only — _The API contract arrives_
- **D-036** A request that arrives while Emergency is open shows after the next load — _Push and the API arrive_
- **D-043** Additions and edits to the catalogue and times are drafts that mark the branch changed; removals are immediate. The mock keeps one copy, so Schedule shows a saved draft at once — _The API contract arrives_
- **D-051** The logo, the branch picture, the gallery and the insurers' logos are tiles — _The API gives picture URLs_
- **D-053** The phone must be 8 digits; the map link must be a Google Maps address and the mock «places» it (a `q` or a path); a link it can't place keeps the branch from publishing — _The API contract arrives_
- **D-061** The admin's answers (refused, approved with the visits left) cannot be reached in the running mock; tests and goldens play them through `FakeBranchDataSource.answer` — _The API contract arrives_

### Waits for the client or other input (5)
- **D-070** iOS needs `PERMISSION_NOTIFICATIONS=1` in the Podfile; the project has none until the first iOS build — _First iOS build_

- **D-008** English copy for screens not drawn in English (error texts) is the developer's translation — _Client reviews `docs/EN_COPY_REVIEW.md` (plan Q5)_
- **D-009** Official logo SVG — _Logo arrives_
- **D-010** Five legal texts — _Texts arrive_
- **D-022** The header date does not roll over at midnight while the app stays open — _Today feature (phase 4)_

## Approvals waiting on the owner
- Whether the first-login sheet must remember it asked (D-069).
- Which notification types open which page (D-020).
- Merging a branch or opening a pull request: never without asking (`CLAUDE.md`).
