# Catalogue: specialities, doctors, times and leave (mock)

Every field below is `ASSUMPTION(api)` until the backend confirms it.
Mock: `assets/mock/schedule.json`, on the same store as
[schedule.md](schedule.md) and [appointments.md](appointments.md).

Additions and edits are drafts the clinic publishes with «حدّث وانشر»;
removals are immediate. The mock keeps one copy, so Schedule reads a
saved draft at once (STATUS D-043, D-048). Every name is
`{ "ar": "…", "en": "…" }`.

## GET catalogue (one branch)
```json
{
  "specialities": [
    { "id": "s-ortho", "name": {}, "services": [{ "id": "v-metal", "name": {} }] }
  ],
  "doctors": [
    {
      "id": "d-fahad",
      "name": {},
      "gender": "male | female",
      "title": {},
      "bio": {},
      "instagram": "https://instagram.com/…",
      "certificates": [{ "ar": "…", "en": "…" }],
      "memberships": [{ "speciality_id": "s-ortho", "services": ["v-metal"] }],
      "week": { "sun": ["16:00", "16:30"], "fri": [] }
    }
  ]
}
```
`name` comes without «د.» (CM-DOC-04). `instagram` may be empty. A day
with no starts is a day off. A doctor is in at least one speciality.

## Specialities and services
- `POST specialities` `{ name }` → the speciality.
- `DELETE specialities/{id}` → `409 speciality_has_doctors` while a
  doctor is in it.
- `POST specialities/{id}/services` `{ name }` → the service.
- `DELETE specialities/{id}/services/{service_id}`: doctors stop giving
  it.

## Doctors
- `PUT doctors` (new when `id` is empty) → the saved doctor. Profile and
  week together.
- `POST doctors/{id}/memberships` `{ speciality_id, services }` →
  `409 already_in_speciality`.
- `DELETE doctors/{id}/memberships/{speciality_id}` →
  `409 last_speciality` for the doctor's only speciality. Bookings stay.
- `GET doctors/{id}/upcoming` → confirmed bookings from now, earliest
  first (the shape in [appointments.md](appointments.md)).
- `DELETE doctors/{id}` → `409 doctor_has_bookings` while any upcoming
  booking remains (R40).

## Week and leave
- `PUT doctors/{id}/week` `{ "sun": ["16:00"], … }`. The server refuses a
  change that drops a booked start (ASSUMPTION(api): the app checks
  first).
- `GET doctors/{id}/leaves` → leave not yet ended, earliest first:
  `{ "id", "from": "2026-12-07", "to": "2026-12-08" }`; `from` equal to
  `to` is one day.
- `POST doctors/{id}/leaves` `{ from, to }` → `422 leave_dates` when `to`
  is before `from`. Bookings on those days stay until cancelled.
- `DELETE leaves/{id}`: the days get their weekly starts back.
