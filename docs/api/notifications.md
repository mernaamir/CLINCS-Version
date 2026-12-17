# Notifications (mock)

Every field below is `ASSUMPTION(api)` until the backend confirms it.
Mock: `assets/mock/notifications.json`; times are stored relative to now
(`minutes_ago`, or `received_day` + `received_time`) so the list stays
fresh.

## GET notifications (all branches, newest first)
```json
{
  "id": "n-1048",
  "branch_id": "hawalli",
  "kind": "booking | emergency | patientCancelled | accountDeleted | adminEmergencyOff | insuranceUpdated | adBooked",
  "at": "2026-12-06T14:08:00+03:00",
  "read": false,
  "appointment": {
    "number": 1048,
    "at": "2026-12-07T16:30:00+03:00",
    "patient_name": "…",
    "holder_name": "…",
    "holder_relation": "…",
    "phone": "50001846",
    "doctor_name": "…",
    "speciality": "…"
  },
  "emergency_number": 312,
  "patient_name": "…",
  "ad_from": "2026-12-11",
  "ad_to": "2026-12-17"
}
```

## POST mark read
`id` → no body. Opening a notification marks it read (KB).

## Device permission and push
The permission is the phone's own (`permission_handler`), not an API. The
device token and push delivery need Firebase and the backend's push setup
and are not built (STATUS D-018, D-069, D-070).
