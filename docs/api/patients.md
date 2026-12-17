# Patients

The Patients page reads `GET /bootstrap` through the shared workspace. The
data source groups `appointments[]` by `patient.id` for the selected branch
and sorts the directory by name. Phone bookings from `blocked[]` are outside
the directory (R58).

| Patient card | Source |
|---|---|
| Name, gender, birth date, phone | Latest appointment with a usable patient name. The card omits missing facts. |
| Appointment count | All returned appointments for that patient at this branch, including cancelled ones. |
| Last appointment | Latest start time among those appointments (D-037). |
| Account holder and relationship | The contract leaves these fields open (Q-4). Patient IDs keep two people with the same phone number separate. |

Rows without a patient ID cannot be grouped. The directory uses only the
appointments supplied by the workspace, whose history coverage is open
(Q-10). Search is local, by name or phone, with Arabic and Western digits.
See [the appointment mapping](appointments.md) and
[backend questions](BACKEND_QUESTIONS.md).
