# All appointments

The day grid and date range share the clinic's `GET /bootstrap` snapshot.
Doctor schedules and legacy blocks are interpreted using the backend answers
from 15 December 2026, Q-26 and Q-40 through Q-47.

## One day

- Rows are the distinct start times in Kuwait wall time. The doctor's plan
  uses leave, then a date-specific `times` exception, then the weekly plan.
  Existing app and phone bookings stay visible on leave days and outside the
  current hours.
- A cell can contain multiple bookings. Cancelled app bookings are struck
  out and excluded from the count. Phone bookings retain the distinct IDs
  from `blocked[]`.
- Future starts show confirmed availability when the branch is published and
  its hours match the published snapshot. Remaining capacity is the start's
  capacity (default 1), less non-cancelled app bookings and matching
  `blocked[]` entries. Draft hours and incomplete blocked-time data use the
  unconfirmed indicator. Weekly writes retain the known capacities for
  times that remain in the week.
- Legacy blocks without a patient are collected by branch, doctor, date and
  start time. An actionable row carries the block ID and opens via
  `DELETE /phone-bookings/{id}`. The shared workspace reflects a successful
  deletion.

## Date range

The inclusive date range lists app bookings and phone bookings for the
selected branch. Both filters stay available on the page and the period
selector remains available when a view fails. Retry refreshes the current
view from the server.

The server returns past and future appointments. The calendar retains its
90-day limit in each direction (D-037).
