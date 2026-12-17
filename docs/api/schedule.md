# Schedule (mock)

Every field below is `ASSUMPTION(api)` until the backend confirms it.
Mock: `assets/mock/schedule.json`, per branch, on the same store as
[appointments.md](appointments.md). Days are given as `day` (offset from
today) and `time` (`HH:mm`, Kuwait).

## GET doctors (one branch)
```json
[
  {
    "id": "d-fahad",
    "name": { "ar": "…", "en": "…" },
    "specialities": [{ "ar": "…", "en": "…" }]
  }
]
```
A doctor with several specialities is listed once (CM-SCHED-07).

## GET days
`branch_id`, `doctor_id`, `from` (date), `count` (14 for the strip, 1 for
a date picked up to 90 days ahead).
```json
[
  {
    "date": "2026-12-06",
    "kind": "working | off | leave",
    "slots": [
      {
        "at": "2026-12-06T16:00:00+03:00",
        "kind": "free | past | app | phone | closed",
        "appointment": { "…": "as in appointments.md" }
      }
    ]
  }
]
```
Leave wins over the weekdays (R21). Starts only, no duration (R22).

## POST phone booking
`branch_id`, `doctor_id`, `at`, `speciality`, `patient_name`,
`birth_date`, `phone` (8 digits).

Errors: `slot_taken` (409) when the start was booked elsewhere first.

## POST close slot / POST open closed slot
`branch_id`, `doctor_id`, `at`.

Errors: `slot_taken` (409) when closing a start that is no longer free;
`slot_not_found` (404) when opening a start that is not closed.
