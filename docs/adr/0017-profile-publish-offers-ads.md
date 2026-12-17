# 0017 — Clinic profile, publishing, offers and ad requests

Date: 2026-12-07 · Status: accepted (phase 9; developer calls, owner may
overrule)

## Context
Phase 9 builds «ملف العيادة» (R4, R27, R47, R51, R77), the missing-fields
list after a refused publish (R37–R39, R48, R53, R62), «العروض» (R31, R32)
and «اطلب إعلان» (R50). UI only, on mock data. Source order: KB behaviour
→ SRS wording → canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Profile fields | Canvas Profile, R4, R47 | Names (ar, en), governorate and area from the admin's lists, addresses (ar, en), phone with +965, Google Maps link with «✓ تم تحديد الموقع». The area belongs to the governorate, so another governorate clears it |
| Opening hours | Canvas Profile, R51 | Seven days, each open or closed with one or more periods picked on the quarter-hour sheet (start, then end). A period that ends first, or two that overlap, are marked at once and block «حفظ» |
| Insurance | Canvas ProfileMedia, R77 | The admin's insurers as a checkbox list with a logo tile; the note about a missing insurer |
| Pictures | Canvas ProfileMedia, R27 | Logo (the account's), branch picture, gallery with up, down and delete. Uploading is disabled with its reason (D-052) |
| Saving | Canvas ProfileMedia, R71 | «حفظ» checks the form, saves a draft and marks the branch changed. Fields turn red only after a refused save; whitespace is empty (R53) |
| Refused publish | Canvas ProfileMissing, R48, R62 | The status bar receives `422 branch_incomplete`, opens «ملف العيادة» and lists what is missing on top. Each item scrolls to its field; the speciality and the doctors open their page. The list follows the form as it is filled |
| Offers list | Canvas Offers, R31 | A card per offer: percent badge, services or text, period, how many bookings, state chip, «إيقاف/تشغيل», «تعديل», «حذف». An ended offer shows «حذف» alone |
| Offer form | Canvas OfferForm, R31, R32 | Discount 1–100, speciality (last option «أخرى (اكتب العرض بنفسك)»), its services as chips or the text (up to 60 characters), من and إلى (the end strictly after the start, shown at once), the patient preview. Another speciality clears the services |
| Ad request | Canvas AdRequest, R50 | Banner or Most searched, a start from tomorrow, 1–12 weeks, the period line, an optional image (disabled, D-052). «أرسل الطلب» shows «انرسل الطلب للإدارة» with «طلب جديد» |
| My requests | Canvas AdRequest, R50 | Type and state (جديد, محجوز, ما تم الحجز), what was asked, the booked period when the admin changed it, the admin's message with «طلب جديد» when declined |

## Conflicts
- **Which pages get «حدّث وانشر»:** the plan text puts the bar on every
  page; the canvas draws it on Profile among others. Built as the canvas
  (Today, Emergency, Profile).
- **Pictures:** the canvas lets the clinic upload; no package is approved.
  Built disabled, with a reason (D-052).

## Not defined anywhere (STATUS rows)
D-050 … D-058.

## Consequences
- `ClinicProfile` entities, `ProfileRepository` and the publish check live
  in `features/appointments` on the shared mock store, so a speciality
  added on «التخصصات والأطباء» clears «ناقص» on the profile.
- `PublishCheck` (in `features/branches/domain`) lets the branch data
  source ask the store what is missing without importing another feature's
  data layer. Mock only; the real server answers the 422.
- `features/profile` (page, cubit) and `features/offers` (offers, form,
  ad request) are new. `BranchStatusBar.onIncomplete` routes a refused
  publish; the shell wires it on Today, Emergency and the profile.
- Offers and ad requests are on their own mock store and repository.
