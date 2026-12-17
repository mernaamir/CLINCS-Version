# Emergency (mock)

Every field below is `ASSUMPTION(api)` until the backend confirms it.
Mock: `assets/mock/emergencies.json`; `minutes_ago` keeps requests fresh.
Today shows only today's requests (R56, R75: no past emergencies).

## GET today (one branch, newest first)
```json
{
  "id": "e-312",
  "number": 312,
  "branch_id": "hawalli",
  "at": "2026-12-06T14:16:00+03:00",
  "status": "new | arrived | notArrived",
  "patient_name": "…",
  "holder_name": "…",
  "holder_relation": "…",
  "phone": "50003861"
}
```

## POST status
`id`, `status` (`arrived | notArrived`, or `new` for undo).
Saved at once, without publishing (R71). Today and the Emergency tab show
the same requests. The «طوارئ ٢٤/٧» switch belongs to the branch
([branches.md](branches.md)).
