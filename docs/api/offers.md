# Offers and ad requests

Offers read `offers[]` from `GET /bootstrap` and use the selected branch's ID.
Every change uses that branch's `updatedAt` and goes through the existing publish flow.

## Offers

- `POST /branches/{branchId}/offers` creates a draft. `PUT /branches/{branchId}/offers/{id}` updates its details. Both use `discount`, `specialityId`, `serviceIds`, `text` when applicable, `from` and `to`. The receipt contains `id` and `updatedAt`.
- The same `PUT` route pauses or resumes an offer with the boolean `paused`. The bootstrap representation uses a nullable pause timestamp.
- `DELETE /branches/{branchId}/offers/{id}` removes the offer. `409` invalidates the branch snapshot. The form maps `422` validation errors to the matching fields.
- Dates are calendar days in Kuwait. `booked` counts bookings associated with the offer.

## Ad requests (R50)

- `POST /branches/{branchId}/ad-requests` sends `multipart/form-data` with `updatedAt`, `type`, `start`, `duration` in weeks (1–12), and `contactEmail` and `contactPhone`. At least one contact value is required. `banner` requires `image`. `most_searched` uses the same multipart route with its contact fields.
- Q-35 specifies 1440 × 600 pixels for banners, JPG, PNG or WebP, up to 8192 KB. The form handles the server's `422` on the corresponding field.
- The success receipt contains an `id`. The app shows it as a new request and refreshes the branch snapshot on the next read. Ad requests go directly to the admin.
- `/bootstrap.adRequests` has an untyped item schema. The app displays branch-scoped records with readable request details and shows an availability message for incomplete records. Q-48 requests examples for the precise status and placement fields.
