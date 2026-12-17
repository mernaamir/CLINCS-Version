# Status

Current state only. Update it in the same commit as the change.

**Phase:** 12 + device alerts permission — Handover: `docs/HANDOVER.md`, stale rows closed, unused `PendingPage` removed; `prototype/` deleted (owner, D-005). Phase 11 + real connectivity — Hardening: the offline bar (D-021) and the English copy review table (D-008). Phase 10 — Settings («الإعدادات»: clinic name, password, freeze and delete requests), new branch and review. Phase 9 — Clinic profile, publishing, offers and ad requests: «ملف العيادة» (details, opening hours, insurers, pictures), the list of what is missing after a refused publish, «العروض» with its form, and «اطلب إعلان» with «طلباتي» (UI only on mock data, owner 2026-12-07). Phases 1–8 complete.
**Branch:** `fix/more-advertising-connection`.

**Branch publication:** Routes the first or approved branch to publish, and an additional draft or rejected branch to review. A successful response is followed by a workspace read for the branch status and revision (Q-39, Q-22).

**More · Attendance:** The selected branch refreshes on entry. Confirmed non-phone appointments become eligible at their start time while the page is open. Marking and undo show loading per appointment and refresh the appointment after a conflict.

**More · Patients:** The directory is built from the selected branch's app bookings in `/bootstrap`. It groups visits by patient ID, counts cancellations and refreshes on entry. History coverage and dependant details are open in the backend questions.

**More · All appointments:** Both views read the branch workspace. One day shows app and phone bookings, cancellations, legacy blocks and confirmed availability from published capacity. Existing bookings stay visible through leave, and the closed-time sheet releases a legacy block by its ID.

**Schedule:** Schedule and All Appointments calculate remaining places from the same published capacity rules. The schedule shows a booking action alongside existing bookings while there is space. Draft schedules and incomplete occupancy data show unconfirmed availability.

**Clinic profile:** The branch photo and gallery upload through the existing image picker. Bootstrap supplies their previews, and a pending preview can be refreshed without another upload. Gallery uploads preserve unsaved profile edits.

**Doctor profile:** A selected photo is uploaded after saving the doctor and weekly hours. A failed photo can be retried against the saved doctor ID. Bootstrap supplies the saved photo URL.

**Settings:** Password changes use the signed-in account revision from `/me`. The form handles the contract's length, wrong current passwords, and a stale revision. The current credential stays in use.

**Settings email:** The email form requires the current password and updates the app session from the returned account. Settings sections live in presentation widgets. The Settings Cubit owns form validation and request state.

**More · Offers:** The selected branch reads offers from `/bootstrap`. Creating, editing, pausing, resuming and deleting use the branch revision and keep the existing draft and publish flow.

**More · Advertising:** The ad request form sends the contact details and banner image through the documented multipart endpoint. The accepted receipt appears as new. History shows branch-scoped records from `/bootstrap` and indicates when the server omits details.

## Phase 1 progress

| Part | State |
|---|---|
| Tooling: strict lints, packages, env/mock.json, lefthook, CI, PR template | Done |
| Core: Result/guard, Failure + mapper + texts, AppConfig, Clock (Kuwait), AppFormat, BidiIsolate, LoadStatus, logger | Done |
| Design system: palette, semantic colours, 8 type tokens, spacing, radii, sizes, motion, theme, Cairo bundled | Done |
| App: DI root, go_router with 4-tab StatefulShellRoute, tab bar, main | Done |
| Tests: architecture, localization, DI, guard, clock, format, shell layouts | Done (225 green at phase 1; 1107 at phase 11) |
| Icons: Lucide through `AppIcons` (ADR 0007), tab bar switched | Done |
| Tab switch motion (`TabSwitcher`, plan §9) | Done |
| Headers: AppHeader, NestedHeader, AuthTop, HeaderLayout | Done |
| The 12 patterns (ADR 0008 for canvas/plan conflicts) | Done |
| PublishBar: 11 states, plan §8 order, on Today, clinic profile and delete-approved only (owner decision) | Done |
| WeekTimes (doctor times editor) and DayProgress (ring, "+1", completion tick and pulse, reduced motion) | Done |
| Component gallery (`test/gallery`) and alchemist goldens, ar and en (ADR 0009) | Done |

Exit condition (plan §12): four empty tabs in ar/en, analyze clean, tests
green, goldens for the components. Met (goldens exist since ADR 0009).

## Features

| Feature | Data | State |
|---|---|---|
| Shell: header on every tab, tab counts, pages inside the tab (ADR 0011) | mock | Built (More in ADR 0015) |
| Branches: picker, selected branch, status bar on Today and Emergency with its requests | connected | Built (ADR 0011, 0014); publish, review, emergency, requests and the clinic name on the server; a new branch is not (phase 4) |
| Notifications: appointments/other, read on tap, alerts sheet, alerts-off banner | mock | Built (ADR 0011) |
| Auth & session: sign-in (errors, wrong details, session ended), register, reset link, pending approval, redirect | mock | Built (ADR 0010) |
| Today, attendance, appointment details, cancel | connected | Built (ADR 0012); reads `/bootstrap`, writes attendance, cancel and «فتح الوقت» (docs/api/appointments.md) |
| Schedule, phone booking, closed times | mock | Built (ADR 0013) |
| Emergency | mock | Built (ADR 0014) |
| More, Patients, All appointments | mock | Built (ADR 0015) |
| Specialities, doctors, times, leave | mock | Built (ADR 0016) |
| Clinic profile, publishing, offers, ad requests | connected (profile) | Built (ADR 0017); «ملف العيادة» reads `/bootstrap` and saves the profile, insurers, removed pictures and the gallery order (docs/api/profile.md); offers and ad requests are mock |
| Settings, new branch, branch requests | mock | Built (ADR 0018) |
| Offline bar, English copy review table | mock | Built (ADR 0019) |

Data column: `mock` → `connected` → `confirmed` (endpoint confirmed by the backend).

## Deferred

| ID | What | Why | Revisit when |
|---|---|---|---|
| D-001 | Only `env/mock.json`; no ApiClient, Dio, dev/staging/prod | No backend or API contract exists (knowledge base says so) | The API contract arrives |
| D-004 | Not-found, validation and unknown failures reuse the server-error text | No drawn text for them | Designer supplies copy |
| D-008 | English copy for screens not drawn in English (error texts) is the developer's translation | Canvas draws English for Today and More only | Client reviews `docs/EN_COPY_REVIEW.md` (plan Q5) |
| D-009 | Official logo SVG | Waiting for the client (Q-13) | Logo arrives |
| D-010 | Five legal texts | Waiting for the owner (س-1) | Texts arrive |
| D-011 | `common_loading` ("جاري التحميل") is screen-reader text the canvas does not draw | Loading needs a spoken label (plan §11) | Designer confirms the wording |
| D-012 | Session kept in memory only; length and expiry unknown | No API contract for tokens | The API contract arrives |
| D-013 | Email already registered shows the shared failure text | No drawn text | Designer supplies copy |
| D-014 | No resend cooldown, reset-link landing page, password rules or attempt limit | Undefined in KB, SRS and canvas (NF-09 only proposed) | Owner or designer decides |
| D-016 | Selected branch kept in memory; starts on the first branch that is not deleted | Not said whether the choice is remembered | Owner decides |
| D-018 | Receiving push (the device token, delivery, tapping a push) is not built; the alerts permission is real | Needs Firebase (a project and its `google-services.json` and `GoogleService-Info.plist`) and the backend's push setup | The API contract and a Firebase project arrive |
| D-069 | The plugin cannot tell «never asked» from «denied once», so `denied` reads as not asked and the first-login sheet may ask again after a first refusal on Android; a refusal just after the prompt, or a permanent one, shows the alerts-off banner | `permission_handler` reports both as `denied` | Owner decides if the sheet must remember it asked |
| D-070 | iOS needs `PERMISSION_NOTIFICATIONS=1` in the Podfile for the plugin; the project has no Podfile yet, so it is added with the first iOS build | `flutter create` generates it on the first build | First iOS build |
| D-019 | Not drawn: notification types beyond the seven, older days in «أخرى» (shown after today with no heading), empty-state message, badge cap, very long names | No design | Designer supplies |
| D-020 | Tapping a notification marks it read; only an emergency also opens Emergency | The KB (R54) says opening a notification marks it read and names no other destination; none was invented | Owner names a destination per notification type |
| D-021 | Offline bar | Plan §8 state, needs connectivity | Built in phase 11; reads the phone since D-066 |
| D-022 | The header date does not roll over at midnight while the app stays open | Rebuilds on navigation only | Today feature (phase 4) |
| D-023 | Phone bookings get no attendance buttons | No source says whether they are marked | Owner decides |
| D-024 | The report «فتح» button is left out | The canvas draws it with no target | The report viewer is designed |
| D-025 | Unmarked appointments after midnight; marking earlier days | Not defined | Owner decides |
| D-026 | What a no-show leads to (patient, counts) | Not defined | Owner decides |
| D-027 | Cancel is offered for a confirmed appointment that already started | KB allows cancelling a confirmed one, without a time limit | Owner confirms |
| D-029 | Off and leave days show no word under their strip chip | The canvas draws none | Designer confirms |
| D-030 | A frozen branch's Schedule shows «الحجز الجديد موقوف» instead of its starts | Prototype; R44 only says booked appointments continue | Owner confirms |
| D-031 | Part of a birth date gives «اختار اليوم / الشهر / السنة» | The canvas draws «اختار الشهر» only | Designer confirms |
| D-032 | «تسكير الوقت بدون حجز» kept | Canvas and SRS CM-PHONE-01 have it; the KB calls closed times legacy | Owner decides |
| D-034 | Today's mock appointments carry the doctor's name in Arabic only | Mock data | The API contract arrives |
| D-035 | The emergency switch works the same for a branch not open to patients (review, draft, frozen, deleted) | No source says otherwise | Owner decides |
| D-036 | A request that arrives while Emergency is open shows after the next load | No live updates without a backend | Push and the API arrive |
| D-037 | Patients count every booking, cancelled included; «آخر موعد» is the latest start; All appointments reaches 90 days each way | The sources define neither | Owner decides |
| D-038 | The colour key adds «مسكّر» and «فات» to the canvas's seven | The table shows both kinds of cell | Designer confirms |
| D-039 | «الأوقات المسكّرة (n)» opens a list of the day's closed times, each opening the Schedule sheet with «فتح الوقت» | The canvas draws the link, not what it opens | Designer confirms |
| D-040 | A speciality filter keeps the doctors who have it and clears a doctor who lacks it; the list matches the appointment's speciality | Not defined | Owner decides |
| D-041 | «ما في مواعيد بهاليوم» and «ما في مواعيد بهالفترة» | No drawn empty state | Designer supplies copy |
| D-042 | Cells and rows in All appointments are read only | The canvas shows no tap target | Owner decides |
| D-043 | Catalogue additions and edits and weekly edits mark the branch as changed. Removing a speciality, service or doctor, or unlinking a doctor, takes effect in the clinic immediately without adding a publish draft (Q-37) | The contract leaves patient visibility after removal unspecified | Backend confirms |
| D-044 | Toasts, confirmations and feminine lines the canvas does not draw are developer copy; certificates are numbered «الشهادة {n}» | Not drawn | Designer supplies copy |
| D-045 | Unlinking a doctor, deleting a service and deleting a leave act at once without a confirmation | No source asks for one | Owner decides |
| D-046 | «رفع صورة» is disabled with its reason | Picking a photo needs an image package | Owner approves a package |
| D-047 | Phone numbers show in full in «حذف الطبيب» and the leave sheet | The canvas masks them «····», but the clinic has to call those patients | Owner decides |
| D-048 | Adding or deleting a leave waits for «حدّث وانشر» like the week (Q-37) | The contract does not state when patients see the leave change | Backend confirms |
| D-049 | Leave can be set up to 90 days ahead | Not defined; the reach of All appointments | Owner decides |
| D-050 | The branch name saved on «ملف العيادة» shows in the header and the branch picker | The contract keeps the name in the profile; owner chose the contract (2026-12-14), see D-088 | — |
| D-051 | The logo, the branch picture, the gallery and the insurers' logos are tiles | The mock has no image files | The API gives picture URLs |
| D-052 | Profile, doctor and banner images open the device gallery and use their respective upload routes | Q-35 specifies the image constraints | Image validation is shown in the corresponding form |
| D-053 | The phone must be 8 digits; the map link must be a Google Maps address and the mock «places» it (a `q` or a path); a link it can't place keeps the branch from publishing | KB R47 says the location must be found, not how | The API contract arrives |
| D-054 | A refused publish answers `422 branch_incomplete` with the field codes; the list's wording for the phone, the hours, the speciality and the doctors, the field errors, the period sheets («بداية الفترة · {day}») and the toasts are developer copy | Only three items and two errors are drawn (ProfileMissing) | Designer supplies copy; the API contract arrives |
| D-055 | Offer and ad dates can be picked up to a year ahead | No limit is written anywhere | Owner decides |
| D-056 | «اطلب عن طريق الواتساب أو الإيميل» is disabled with its reason | Opening them needs a package and the admin's contacts | Owner approves a package and gives the contacts |
| D-057 | «حفظ» saves the profile as a draft; leaving the page drops what was not saved | The canvas draws no unsaved state | Owner decides |
| D-058 | Pausing, resuming and deleting an offer act at once without a confirmation, and are drafts; an ended offer can only be deleted | The canvas draws no confirmation; the ended card shows «حذف» alone | Owner decides |
| D-059 | «تغيير» opens the email form in Settings | `PUT /account/email` requires the current password and account revision | The response updates the session and displayed email |
| D-060 | A freeze and a delete are separate requests: each can be open once, both together (R52); only a published branch can be frozen | R52 says the admin decides each; no rule on two at a time, and no freeze for a draft or a review | Owner confirms |
| D-061 | The admin's answers (refused, approved with the visits left) cannot be reached in the running mock; tests and goldens play them through `FakeBranchDataSource.answer` | No admin side exists | The API contract arrives |
| D-062 | Errors, toasts, confirm sheets and the in-between texts of the new-branch steps in Settings and «فرع جديد» are developer copy | The canvas draws the pages, not these | Designer supplies copy |
| D-063 | A new branch's first save does not ask for opening hours, and «إرسال للمراجعة» does not either; «حدّث وانشر» still does (R53) | The canvas NewBranch says the hours come after, from «ملف العيادة» | Owner confirms |
| D-064 | The new-branch steps open the existing doctors and times pages inside the wizard. Adding a doctor returns to the wizard; the back button returns from either step | The wizard stays on the navigation stack and updates when the draft is saved | Done |
| D-065 | Renaming the clinic leaves every branch that is not deleted with changes to publish | `PUT /account/name` says so; owner chose the contract (2026-12-14) | — |
| D-066 | The offline bar reads the phone's network state through `connectivity_plus` (owner approved it: 160/160 pub points, 4,100+ likes, 5M downloads a month, fluttercommunity.dev) | — | Done |
| D-068 | The bar says a network is connected, not that the internet is reachable: a Wi-Fi with no uplink shows no bar, and a request that fails still shows `NetworkFailure` on its screen | The plugin reports interfaces, not reachability | Owner decides if a real probe is wanted |
| D-067 | The offline bar sits above the tab bar and has the one line «ما في اتصال بالإنترنت»; nothing reloads when the connection returns | Plan §8 names the state; no copy, position or reconnect behaviour is written | Designer decides |
| D-071 | A phone booking cannot be told from an app booking: every appointment reads as booked in the app (Q-1) | `Appointment` in `clinic-v1.yaml` has no source | Backend answers `docs/api/BACKEND_QUESTIONS.md` |
| D-072 | «فتح الوقت» deletes `/phone-bookings/{id}` with the appointment id (Q-2) | The contract does not link the two ids | Backend answers |
| D-073 | The booking number is the appointment id (Q-3) | No number field | Backend answers |
| D-074 | The holder's name and relation of a family booking are not shown (Q-4) | Not in `patient` | Backend adds them |
| D-075 | A report's type is its file name's extension, empty without one (Q-5) | No type field | Backend answers |
| D-076 | One `blocked` item counts as one closed time of its day (Q-6) | `blocked[]` items are undescribed | Backend describes them |
| D-077 | Every 409 on attendance or cancel reads as stale: the shared conflict text shows and the day reloads from the server; 422 shows the shared validation text (Q-7) | No message codes are listed | Backend lists them |
| D-078 | Attendance keeps the status sent and the `updatedAt` returned; cancel keeps the reason sent (Q-8, Q-9) | Both answers carry no appointment | Backend confirms |
| D-079 | Today reloads `/bootstrap` on retry after a failure, when the app comes back, and after a 409; a branch switch reuses the snapshot (Q-10, Q-11) | No light endpoint, push or interval | Backend answers |
| D-080 | The patient's name shows in Arabic when given, else English; doctor and speciality names follow the interface language, an empty side showing the other (Q-12, Q-13) | `Bilingual` everywhere | Backend answers |
| D-081 | Notifications keep the doctor and speciality names in Arabic | `ClinicNotification` holds one name | Notifications are connected |
| D-082 | `CLAUDE.md` asks for `env/mock.json`, but `AppConfig` refuses mock mode since the server connection | Owner switched the app to the server | Owner updates `CLAUDE.md` or brings mock mode back |
| D-083 | A review, an open request and the admin's answers show only after the clinic sends them, until the next load (Q-16) | `review` and `requests` of `/bootstrap` are undescribed | Backend describes them |
| D-084 | A refused publish or review lists the logo, the specialities and the doctors from the server; the profile's fields come from the app's own check (Q-21) | `branch: true` names no field | Backend answers |
| D-085 | What patients see of the emergency switch is taken as the saved value at load; a change shows «بانتظار النشر» until published, and every save is a change to publish (Q-28, Q-29) | The contract sends the saved switch only | Backend answers |
| D-086 | «فرع جديد» sends the validated profile with seven empty opening days and an empty department list, then reads the new draft from `/bootstrap` before saving selected insurance (Q-17, Q-38) | Hours and departments are filled in after creation in the current flow | Backend confirms empty lists and immediate visibility |
| D-087 | «حفظ» on «ملف العيادة» is several requests in a row (profile, insurers, picture deletes, one per gallery move); one that fails leaves the ones before it saved (Q-32) | The contract has no single save | Backend answers |
| D-088 | A saved profile renames the branch in the header and the picker and leaves the branch with changes to publish (Q-33) | The contract keeps the name in `profile` | Backend confirms |
| D-089 | Hours are read Sunday first; governorates, areas and insurers are read as `{id, name}`; the specialities are sent back unchanged with the profile (Q-18, Q-19, Q-20) | `/bootstrap` leaves them undescribed | Backend answers |
| D-090 | A saved map link counts as placed; a new one is only checked to be Google Maps (Q-30, Q-31) | The contract has no place result | Backend answers |
| D-091 | Adding a leave reloads `/bootstrap` and reads the saved exception as `{id, kind, from, to}` (Q-24) | The write returns a branch revision and the read shape is unspecified | Backend confirms |
| D-092 | Saving a week preserves `capacity` for retained starts (Q-25) | The editor has no capacity control and omission resets a start to one place | Existing capacities survive an edit |
| D-093 | Doctor removal requires cancellation of the upcoming bookings and a fresh check of `/bootstrap` before deletion (Q-10, Q-26) | The appointment horizon and the server's removal guard are unspecified | Backend confirms |
| D-094 | Doctor details are saved before the week, and linking precedes saving selected services (Q-36) | The operations use separate endpoints and the branch revision | Backend confirms partial save behavior |
