# Clinic profile and the publish check

## Connected (`clinic-v1.yaml`)

`ApiProfileDataSource` reads «ملف العيادة» from the `/bootstrap` snapshot
and saves it with the branch's `updatedAt` (`BranchWriter`). Open points:
[BACKEND_QUESTIONS.md](BACKEND_QUESTIONS.md) Q-18 to Q-20, Q-30 to Q-35.

| App | Server |
|---|---|
| name, address, governorate, area, phone, map link | `branches[].profile` |
| opening hours, Sunday first, `HH:mm` | `profile.hours` (Q-19) |
| insurers | `branches[].insuranceIds`; the list from `insurance` (Q-20) |
| governorates and areas | `governorates` (Q-20) |
| branch picture | `branches[].photo` (a URL) |
| gallery, in order | `branches[].insidePhotos[{id, url}]` |
| logo | `branches[].logo`, else `account.logo` (owner) |
| a saved link has its place | no field: a link the server keeps (Q-30) |

«حفظ», after the app has checked every field (all are required):
1. `PUT /branches/{id}/profile` `{updatedAt, profile}`; `departments` go back
   unchanged (Q-18).
2. `PUT /branches/{id}/insurance` `{updatedAt, ids}`, when the insurers changed.
3. `DELETE /branches/{id}/media/branch` `{updatedAt}`, when the picture was removed.
4. `DELETE /branches/{id}/media/gallery` `{updatedAt, photoId}` per removed picture.
5. `POST /branches/{id}/media/gallery` `{updatedAt, photoId, by: -1}` per move
   up, until the server has the new order (owner: `-1` moves a picture one
   place up; the server keeps the order). The logo and the branch picture
   are not ordered.

Each request carries the `updatedAt` the last one returned; nothing is
reloaded after it (Q-32). The snapshot takes the saved profile, the branch
its name and «changes to publish» (Q-33), so the header shows the new name.
A 409 reloads `/bootstrap`. A 422 that names a field of the form shows under
it; any other profile 422 is a message (Q-34).

«تغيير» next to the logo opens the device photo library and sends the selected
file immediately to `POST /branches/{id}/media/logo` as multipart `image` with
the branch's `updatedAt`. The upload can return `photoId: null`; the app
reads the branch logo from `/bootstrap`. If that read fails or the logo
has not appeared, the app reports the accepted upload and the pending
preview. A 422 for invalid image dimensions asks the user to
try a square 512 × 512 logo, the existing recommended size. The server
defines which sizes it accepts (Q-35).

A blank form for a new branch takes the lists and the account logo from
`/bootstrap`. Its first save sends the whole profile to `POST /branches`,
with seven empty days and no departments (Q-17). The app then reloads
`/bootstrap` and saves selected insurers using the new branch's `updatedAt`.
An unchanged profile needs no second write. If the reload or insurance
save fails, a retry continues with the id already returned by the server.

## Mock (before the server)

Every field below is `ASSUMPTION(api)` until the backend confirms it.
Mock: `assets/mock/profile.json`, on the same store as
[catalogue.md](catalogue.md). Saving is a draft the clinic publishes with
«حدّث وانشر» (STATUS D-057). Every name is `{ "ar": "…", "en": "…" }`.

## GET profile (one branch)
```json
{
  "logo": "image id, the account's, or null",
  "governorates": [{ "id": "hawalli", "name": {}, "areas": [{ "id": "salmiya", "name": {} }] }],
  "insurers": [{ "id": "gig", "name": {} }],
  "profile": {
    "name": {},
    "governorate": "hawalli",
    "area": "salmiya",
    "address": {},
    "phone": "22614480",
    "maps_url": "https://maps.app.goo.gl/…",
    "maps_resolved": true,
    "hours": { "sun": [["09:00", "21:00"]], "tue": [["09:00", "13:00"], ["16:00", "21:00"]], "fri": [] },
    "insurers": ["gig"],
    "branch_image": "image id or null",
    "gallery": ["image ids, in order"]
  }
}
```
The governorates and the insurers are the admin's lists (R4, R77). A day
with no period is closed. `phone` is eight digits, without +965. The
logo belongs to the account and shows on every branch (R27). A branch
the clinic has not filled in comes back with empty values.

## PUT profile
The whole `profile` object → the saved one.
- `422 profile_invalid` with `field_codes`, field → codes, for: `nameAr`,
  `nameEn`, `governorate`, `area`, `addressAr`, `addressEn` (`required`,
  whitespace counts as empty), `phone` (`required`, `length`), `mapsUrl`
  (`required`, `not_google`, `unresolved`) and `hours` (`required`: every
  day closed, a period that does not end after it starts, or two that
  overlap, R51).
- The server places the link (`maps_resolved`) when `maps_url` changes
  (R47). The mock accepts `maps.google.com` with a `q`, `maps.app.goo.gl`
  with a path and any other Google Maps address with a path (STATUS D-053).
- Pictures are not sent here: uploading, replacing and ordering them is a
  separate contract, not built (STATUS D-051, D-052).

## Blank profile (new branch)
`GET profile-options` → the governorates, areas and insurers with an empty
profile, for a branch not created yet. The first save of a new branch does
not require `hours` (STATUS D-063); publishing does.

## Publishing (R48, R62)
`POST branches/{id}/publish` answers `422 branch_incomplete` with the
same `field_codes`, plus `logo` and `specialities` (`required`) and
`doctors` when a doctor misses a field the admin edited. The app lists
them on «ملف العيادة»; `specialities` and `doctors` open
«التخصصات والأطباء» (STATUS D-054).
