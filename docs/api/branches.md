# Branches (connected)

Contract: `clinic-v1.yaml` 1.0.0. Open points: [BACKEND_QUESTIONS.md](BACKEND_QUESTIONS.md).

Each write to an existing branch sends its `updatedAt` and keeps the one the
server answers (`BranchWriter`); a 409 makes the next load read
`/bootstrap` again.
If the reload still echoes an `updatedAt` replaced by a confirmed write,
the next request uses the revision returned by the write. A different
revision from `/bootstrap` takes precedence.

| App action | Endpoint | Shown after it |
|---|---|---|
| load | `GET /bootstrap` → `account`, `branches[]` | `state`, `published` and `review.status` drive the branch lifecycle (Q-16) |
| «طوارئ ٢٤/٧» | `PUT /branches/{id}/emergency` `{on}` | saved switch, a change to publish (Q-28, Q-29) |
| submit branch for publication | `POST /branches/{id}/publish` for absent, null or approved review. `POST /branches/{id}/review` for draft or rejected review. | `/bootstrap` supplies the resulting state and revision (Q-22, Q-39) |
| request / withdraw freeze, unfreeze, delete, restore | `POST` / `DELETE /branches/{id}/requests/{type}` | pending with today's date / none (Q-16) |
| «حفظ اسم العيادة» | `PUT /account/name` `{updatedAt, name}` | every open branch has changes to publish (owner, 2026-12-14) |
| new branch | `POST /branches` with the profile, then `GET /bootstrap` | selects the draft returned by `/bootstrap`; saves selected insurers with its `updatedAt` (Q-17, Q-38) |

`{ok: false}` from publish or review becomes `422 branch_incomplete` with
`logo`, `specialities` and `doctors`; the profile's own fields are checked
by the app (Q-21).

# Branches (mock)

The mock data the tests use: `assets/mock/branches.json`.

## GET clinic branches
```json
{
  "clinic": { "ar": "…", "en": "…" },
  "branches": [
    {
      "id": "hawalli",
      "name": { "ar": "حولي", "en": "Hawalli" },
      "lifecycle": "draft | review | approved | rejected | published | frozen | deleted",
      "request": "none | unfreeze_pending | unfreeze_rejected | delete_pending | delete_approved | restore_pending | restore_rejected",
      "has_changes": true,
      "restore_days_left": 442,
      "emergency_on": true,
      "emergency_live": true
    }
  ]
}
```
## Requests (each answers the updated branch)
| Action | Effect in the mock |
|---|---|
| publish | `published`, `has_changes: false`, `emergency_live` takes `emergency_on` |
| set emergency (`on`) | `emergency_on`; `has_changes` while it differs from `emergency_live` or other edits wait |
| request / cancel unfreeze | `request: unfreeze_pending` / `none` |
| request / cancel restore | `request: restore_pending` / `none` |
| request / cancel freeze | `freeze: pending` / `none`, `freeze_requested_on`; 409 `request_pending` if open, 409 `branch_state` unless published |
| request / cancel delete | `request: delete_pending` / `none`, `requested_on`; 409 `request_pending` if one is open, 409 `branch_state` if deleted |
| create branch (names) | the new branch, `lifecycle: draft` |
| send for review | `lifecycle: review`; 422 `branch_incomplete` with the field codes (opening hours not asked) |
| rename clinic (names) | the saved names; every open branch has changes |

An answered request arrives on the branch: `freeze: rejected` or
`request: delete_rejected` with the day it was sent; `delete_approved`
carries `approval {remaining, last}`. ASSUMPTION(api): all of this
(STATUS D-060, D-061).

`emergency_on` is «طوارئ ٢٤/٧» as the clinic saved it (a draft, R57);
`emergency_live` is what patients see now. An admin change is immediate
on both and arrives as an «أخرى» notification (not mocked).

Unknown branch: 404 `branch_not_found`.
