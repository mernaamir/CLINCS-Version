# Appointments (connected)

Contract: `clinic-v1.yaml` 1.0.0. Open points are asked in
[BACKEND_QUESTIONS.md](BACKEND_QUESTIONS.md); each one is marked
`ASSUMPTION(api): Q-n` in the code.

## Read: `GET /bootstrap`

Today reads `appointments[]` (schema `Appointment`), `doctors[]`,
`formerDoctors[]`, `branches[].profile.departments[]` and `blocked[]` from the
one workspace snapshot (`WorkspaceRemoteDataSource`). The client keeps the
appointments whose `day` is today in Kuwait (R2) for the selected branch.

| Contract field | App field | Note |
|---|---|---|
| `id` | `id`, `number` | number = id (Q-3) |
| `branchId`, `doctorId` | `branchId`, `doctorId` | |
| `day` + `time` | `at` | Kuwait wall clock |
| `status` | `status` | `not_attended` → `notAttended` |
| `updatedAt` | `version` | opaque, sent back on attendance |
| `doctorId` → `doctors[].name` | `doctorName` | bilingual |
| `specialityId` → `departments[].name` | `speciality` | bilingual |
| `patient.name` | `patientName` | Arabic, else English (Q-12) |
| `patient.phone`, `birthDate`, `gender` | same | |
| `patient.medical[]` | `answers` | |
| `patient.reports[]` | `reports` | kind from the file name (Q-5) |
| `cancellation.reason` | `cancelReason` | |
| — | `source` | always `app` (Q-1) |
| `patient.id` | `patientId` | identifies a person in the Patients directory |
| — | `holderName`, `holderRelation` | not sent (Q-4) |
| `blocked[]` of today | `closedSlots` | one item = one closed time (Q-6) |

## Attendance: `PUT /appointments/{id}/attendance`

Body `{updatedAt, status}`, `status` one of `confirmed` (undo), `attended`,
`not_attended`. Answers `{updatedAt}`; the app keeps the status it sent (Q-8).
A `409` reloads the snapshot (Q-7).

## Cancel: `POST /appointments/cancel`

Body `{ids: [id], reason}`. Answers `204`; the appointment becomes
`cancelled` with the reason (R17, Q-9).

## Open a phone booking's time: `DELETE /phone-bookings/{id}`

Answers `204`; the booking leaves the day. The id is the appointment id (Q-2).
